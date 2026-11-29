unit CM.GitReview;

{ Cruza as revisoes guardadas com o Git: que ficheiros revistos mudaram desde a revisao.

  Cada ficheiro guarda o commit em que foi revisto (TUnitState.Rev). Aqui comparam-se esses
  commits com o estado actual do repositorio (incluindo o que ainda nao foi gravado no Git). As
  revisoes antigas, feitas antes de existir este registo, ganham o commit que era o actual na hora em
  que foram concluidas. Sem Git, ou fora de um repositorio, nao ha nada para mostrar. }

interface

uses
  System.SysUtils, System.Classes, System.Math, System.Generics.Collections, CM.Analyzer, CM.Store, CM.Stats, CM.Vcs;

type
  // um ficheiro revisto copiado na thread da interface, para a consulta ao Git correr em segundo plano
  TReviewSnap = record
    Path: string;
    Rev: string;                    // commit da revisao ('' = revisao antiga: deduz-se da hora)
    Ts: Int64;                      // hora da conclusao (ms)
  end;

  TGitReviewResult = record
    Head: string;                   // commit actual ('' = sem Git / sem repositorio)
    Stale: THashSet<string>;        // caminhos dos ficheiros revistos que mudaram desde a revisao
    Backfilled: Integer;            // revisoes antigas a que se deduziu o commit (o progresso mudou)
    Backfill: TArray<TReviewSnap>;  // as revisoes antigas com o commit deduzido em Rev (por gravar no progresso)
  end;

// o resultado e de quem chama (liberta Stale). Tudo seguido: le o Git e grava os commits deduzidos
function FindStaleReviews(const ARoot: string; AScan: TProjectScan; AState: TProgressState): TGitReviewResult;
// os ficheiros revistos (menos os "por rever") com commit ou hora de conclusao; corre na thread da interface
function SnapReviews(AScan: TProjectScan; AState: TProgressState): TArray<TReviewSnap>;
// o historico completo so faz falta se alguma revisao antiga ainda nao tem commit
function NeedsTimeline(const ASnaps: TArray<TReviewSnap>): Boolean;
// so le o controlo de versoes (pode correr em segundo plano): nao mexe no progresso, Backfilled fica 0
function ComputeStaleReviews(const ARoot: string; const ASnaps: TArray<TReviewSnap>): TGitReviewResult;
// grava os commits deduzidos onde o ficheiro continua como foi copiado (sem commit, mesma hora); devolve quantos
function ApplyBackfill(AState: TProgressState; const ABackfill: TArray<TReviewSnap>): Integer;
// texto para a dica de um ficheiro alterado: quantos commits desde a revisao e o ultimo
function StaleHint(const ARoot, ARev, ARelPath: string): string;

implementation


uses
  CM.Lang;
function FindStaleReviews(const ARoot: string; AScan: TProjectScan; AState: TProgressState): TGitReviewResult;
begin
  if (AScan = nil) or (AState = nil) or (ARoot = '') then
  begin
    Result := Default(TGitReviewResult);
    Result.Stale := THashSet<string>.Create;
    Exit;
  end;
  Result := ComputeStaleReviews(ARoot, SnapReviews(AScan, AState));
  Result.Backfilled := ApplyBackfill(AState, Result.Backfill);
end;

function SnapReviews(AScan: TProjectScan; AState: TProgressState): TArray<TReviewSnap>;
var
  U: TUnitInfo;
  S: TUnitState;
  Snap: TReviewSnap;
  List: TList<TReviewSnap>;
begin
  Result := nil;
  if (AScan = nil) or (AState = nil) then
    Exit;
  List := TList<TReviewSnap>.Create;
  try
    for U in AScan.Units do
    begin
      S := AState.Find(U.Path);
      // sem commit nem hora nao ha com que comparar (o mesmo criterio de BackfillRevisions)
      if (S = nil) or ((S.Rev = '') and (S.Ts <= 0)) or (ReviewOfUnit(U, AState) = rsPending) then
        Continue;
      Snap.Path := U.Path;
      Snap.Rev := S.Rev;
      Snap.Ts := S.Ts;
      List.Add(Snap);
    end;
    Result := List.ToArray;
  finally
    List.Free;
  end;
end;

function NeedsTimeline(const ASnaps: TArray<TReviewSnap>): Boolean;
var
  Snap: TReviewSnap;
begin
  for Snap in ASnaps do
    if Snap.Rev = '' then
      Exit(True);
  Result := False;
end;

function ComputeStaleReviews(const ARoot: string; const ASnaps: TArray<TReviewSnap>): TGitReviewResult;
var
  Groups: TObjectDictionary<string, TList<string>>;
  Pair: TPair<string, TList<string>>;
  Snap, Found: TReviewSnap;
  Changed: THashSet<string>;
  Timeline: TArray<TCommitTime>;
  Backfill: TList<TReviewSnap>;
  List: TList<string>;
  Rev, Path: string;
begin
  Result := Default(TGitReviewResult);
  Result.Stale := THashSet<string>.Create;
  try
    if ARoot = '' then
      Exit;
    Result.Head := VcsHead(ARoot);
    if Result.Head = '' then
      Exit;
    // o "git log" completo so quando alguma revisao antiga ainda precisa do commit
    if NeedsTimeline(ASnaps) then
      Timeline := VcsTimeline(ARoot);

    // agrupa por commit de revisao: uma consulta ao Git por commit, nao por ficheiro
    Groups := TObjectDictionary<string, TList<string>>.Create([doOwnsValues]);
    Backfill := TList<TReviewSnap>.Create;
    try
      for Snap in ASnaps do
      begin
        Rev := Snap.Rev;
        if Rev = '' then
        begin
          Rev := CommitAt(Timeline, Snap.Ts div 1000);
          if Rev = '' then
            Continue;
          Found := Snap;
          Found.Rev := Rev;
          Backfill.Add(Found);
        end;
        if not Groups.TryGetValue(Rev, List) then
        begin
          List := TList<string>.Create;
          Groups.Add(Rev, List);
        end;
        List.Add(Snap.Path);
      end;
      Result.Backfill := Backfill.ToArray;
      for Pair in Groups do
      begin
        Changed := THashSet<string>.Create;
        try
          if VcsChangedSince(ARoot, Pair.Key, Changed) then
            for Path in Pair.Value do
              if Changed.Contains(Path) then
                Result.Stale.Add(Path);
        finally
          Changed.Free;
        end;
      end;
    finally
      Backfill.Free;
      Groups.Free;
    end;
  except
    Result.Stale.Free;
    Result.Stale := nil;
    raise;
  end;
end;

function ApplyBackfill(AState: TProgressState; const ABackfill: TArray<TReviewSnap>): Integer;
var
  Snap: TReviewSnap;
  S: TUnitState;
begin
  Result := 0;
  if AState = nil then
    Exit;
  for Snap in ABackfill do
  begin
    S := AState.Find(Snap.Path);
    // entretanto pode ter sido revisto de novo ou reposto: a deducao ja nao vale
    if (S <> nil) and (S.Rev = '') and (S.Ts = Snap.Ts) then
    begin
      S.Rev := Snap.Rev;
      Inc(Result);
    end;
  end;
end;

function StaleHint(const ARoot, ARev, ARelPath: string): string;
const
  Shown = 3;
var
  Commits: TArray<TVcsCommit>;
  I: Integer;
begin
  Commits := VcsCommitsSince(ARoot, ARev, ARelPath, Shown + 1);
  if Length(Commits) = 0 then
    Exit(TrF('Mudou desde a revisão (alterações ainda por gravar no %s)', [VcsName(DetectVcs(ARoot))]));
  Result := Tr('Mudou desde a revisão:');
  for I := 0 to Min(Shown, Length(Commits)) - 1 do
    Result := Result + sLineBreak + Commits[I].Date + ' · ' + Commits[I].Author + ' · ' + Commits[I].Subject;
  if Length(Commits) > Shown then
    Result := Result + sLineBreak + '…';
end;

end.
