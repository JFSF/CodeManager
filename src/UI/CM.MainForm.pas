unit CM.MainForm;

{ Janela principal: barra lateral de navegacao + tres paginas (Projeto, Mapa, Checklist).
  A janela guarda o estado partilhado (definicoes, projecto activo, analise, progresso), a
  persistencia, o tema e a navegacao; cada pagina vive na sua unit (CM.Pages.*) e fala com a
  janela pela interface IPageHost. }

interface

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math, System.IOUtils,
  System.Generics.Collections, System.StrUtils,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Edit, FMX.Printer,
  CM.Lang, CM.Deps, CM.DepsReport, CM.Theme, CM.Controls, CM.TreeList, CM.Analyzer, CM.Store, CM.SafeFile, CM.SonarModel, CM.Sonar, CM.Secrets, CM.Stats, CM.History, CM.Plan, CM.Export, CM.Print,
  CM.GitHub, CM.Pages.Host, CM.Pages.Project, CM.Pages.Map, CM.Pages.Checklist, CM.Pages.Dashboard, CM.Pages.Graph, CM.Pages.Sbom, CM.Pages.Classes, CM.Pages.Code, CM.Pages.Appearance, CM.Pages.About;

type
  TMainForm = class(TForm, IPageHost)
  private
    FSettings: TAppSettings;
    FProfile: TProjectProfile;
    FScan: TProjectScan;
    FPlan: TProjectScan;          // analise do documento do plano (nil sem plano)
    FPlanView: TProjectScan;      // codigo cruzado com o plano (so existe com os dois)
    FPlanSummary: TPlanSummary;
    FState: TProgressState;
    FHistory: THistory;
    FPage: TPage;
    FShuttingDown: Boolean;
    FStartupNote: string;          // aviso a mostrar quando a janela estiver pronta
    FDirtyState: Boolean;
    FDirtySettings: Boolean;
    FDirtyHistory: Boolean;
    FSaveTimer: TTimer;
    FSonar: TSonarSnapshot;          // a ultima consulta bem sucedida ao SonarQube (opcional)
    FSonarJob: ISonarJob;            // a consulta em curso, em segundo plano
    FSonarTimer: TTimer;             // vigia a consulta (a thread nao toca na janela)
    FSonarMessage: string;
    FToastTimer: TTimer;           // adia o aviso até a janela estar visível e com a geometria final
    FPendingToast: string;
{$IFDEF DEBUG}
    FDevQueue: TStringList;
    FDevTimer: TTimer;
    FDevWait: Integer;
{$ENDIF}

    // estrutura
    FRail: TCMPanel;
    FContent: TCMControl;
    FHeader: TCMControl;
    FPages: TCMControl;
    FNav: array[TPage] of TCMNavButton;
    FPageBox: array[TPage] of TCMControl;
    FThemeBtn: TCMButton;
    FTitle: TCMLabel;
    FSubtitle: TCMLabel;
    FBadge: TCMPanel;
    FBadgeLabel: TCMLabel;
    FToast: TCMToast;

    // paginas
    FProject: TProjectPage;
    FMap: TMapPage;
    FCk: TChecklistPage;
    FDashboard: TDashboardPage;
    FGraph: TGraphPage;
    FSbom: TSbomPage;
    FClasses: TClassesPage;
    FCode: TCodePage;
    FAppearance: TAppearancePage;
    FAbout: TAboutPage;

    procedure BuildUI;
    procedure BuildRail;
    procedure BuildHeader;

    procedure ApplyTheme;
    procedure ThemeClick(Sender: TObject);
    procedure NavClick(Sender: TObject);
    function ActiveList: TCMTreeList;
    procedure SaveTick(Sender: TObject);
    procedure ToastTick(Sender: TObject);
    procedure SaveAll;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

    // IPageHost
    function GetAppSettings: TAppSettings;
    function GetCurrentProfile: TProjectProfile;
    function GetCurrentScan: TProjectScan;
    function GetCurrentState: TProgressState;
    function GetCurrentHistory: THistory;
    function GetShuttingDown: Boolean;
    function GetHasPlan: Boolean;
    function GetPlanSummary: TPlanSummary;
    function GetCurrentPlanView: TProjectScan;
    function GetCurrentSonar: TSonarSnapshot;
    function GetSonarBusy: Boolean;
    function GetSonarMessage: string;
    function SonarConfig(out AConfig: TSonarConfig): Boolean;
    procedure SetSonar(ASnapshot: TSonarSnapshot; const AMessage: string);
    procedure SonarTick(Sender: TObject);
    procedure RequestSonarRefresh;
    function MapScan: TProjectScan;
    function SwapPlanView: TProjectScan;
    procedure Toast(const AText: string);
    procedure SetLanguage(ALang: TLang);
    procedure RebuildUI(const AMessage: string);
    procedure MarkStateDirty;
    procedure MarkSettingsDirty;
    procedure CaptureHistory(const St: TStats);
    procedure ShowPage(APage: TPage);
    procedure AppearanceChanged(ARebuild: Boolean);
    procedure OpenCode(AUnit: TUnitInfo; AMethodIndex: Integer);
    procedure OpenCodeAt(AUnit: TUnitInfo; ALine: Integer);
    procedure SelectProject(AProfile: TProjectProfile);
    procedure DetachProfile;
    procedure BindScan(AScan, APlan: TProjectScan);
    procedure UpdateAll;
    procedure UpdateHeader;
    procedure RefreshAllLists;
    procedure ScanChangesApplied(const AFlashKeys: TArray<string>);
    function ExportMapHtml(AQuiet: Boolean): Boolean;
    procedure ExportChecklistHtml;
{$IFDEF DEBUG}
    procedure DevTick(Sender: TObject);
    procedure DevExec(const ACmd: string);
    procedure DevOpenCode(const AArg: string);
    procedure DevSonarDemo;
    procedure DevPrintPreview(APage, ADpi: Integer; ALandscape: Boolean; const AFile: string);
{$ENDIF}
    procedure FitRail;
  protected
    procedure DoShow; override;
    procedure Resize; override;
  public
    procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState); override;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
{$IFDEF DEBUG}
    // Modo de desenvolvimento (so em compilacoes DEBUG): executa um guiao interno, ex.:
    //   CodeManager.exe --dev "page:map;wait:1;click:900,212;shot:out.png;quit"
    procedure DevRun(const AScript: string);
{$ENDIF}
  end;

var
  MainForm: TMainForm;

implementation

uses
  Winapi.Windows;

// idioma do Windows: pt, fr e de tem traducao; qualquer outro usa o ingles
function SystemLang: TLang;
begin
  case GetUserDefaultUILanguage and $3FF of
    LANG_PORTUGUESE: Result := lgPt;
    LANG_FRENCH: Result := lgFr;
    LANG_GERMAN: Result := lgDe;
  else
    Result := lgEn;
  end;
end;

// texto do aviso quando um ficheiro de dados não pôde ser lido
function ReadFailure(const AWhat: string; E: Exception): string;
begin
  if E is EDataFileCorrupt then
    Result := TrF('Não foi possível ler %s: o ficheiro está danificado e não há cópia de segurança.', [AWhat])
  else
    Result := TrF('Não foi possível ler %s (%s).', [AWhat, E.Message]);
end;

function ProjectFinalizedTitle: string;
begin
  Result := Tr('PROJETO FINALIZADO');
end;

{ TMainForm }

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'CodeManager';
  Width := 1360;
  Height := 860;
  Constraints.MinWidth := 1040;
  Constraints.MinHeight := 640;
  Position := TFormPosition.ScreenCenter;
  OnClose := FormClose;

  FSettings := TAppSettings.Create;
  FState := TProgressState.Create;
  FHistory := THistory.Create;
  try
    FSettings.Load;
    if FSettings.RecoveredFromBackup then
      FStartupNote := Tr('As definições estavam danificadas: foram recuperadas da cópia de segurança.');
  except
    on E: Exception do   // definicoes ilegiveis: recomecar com os valores por omissao
      FStartupNote := ReadFailure(Tr('as definições'), E) + Tr(' A recomeçar.');
  end;
  SetLang(LangFromCode(FSettings.Language, SystemLang));
  if FSettings.Theme = 'dark' then
    SetThemeMode(tmDark)
  else if FSettings.Theme = 'light' then
    SetThemeMode(tmLight)
  else if SystemPrefersDark then
    SetThemeMode(tmDark)
  else
    SetThemeMode(tmLight);
  ApplyAppearance(AppearanceFromSettings(FSettings));

  FSaveTimer := TTimer.Create(Self);
  FSaveTimer.Enabled := False;
  FSaveTimer.Interval := 700;
  FSaveTimer.OnTimer := SaveTick;
  FSonarTimer := TTimer.Create(Self);
  FSonarTimer.Enabled := False;
  FSonarTimer.Interval := 250;
  FSonarTimer.OnTimer := SonarTick;
  FToastTimer := TTimer.Create(Self);
  FToastTimer.Enabled := False;
  FToastTimer.Interval := 150;
  FToastTimer.OnTimer := ToastTick;

  BuildUI;
  ApplyTheme;
  ShowPage(pgProject);

  if FSettings.Projects.Count = 0 then
    FProject.NewProject
  else
  begin
    FProject.RefreshProjectList;
    FProfile := FSettings.FindProject(FSettings.ActiveProjectId);
    if FProfile = nil then
      FProfile := FSettings.Projects[0];
    SelectProject(FProfile);
  end;
  if FStartupNote <> '' then
  begin
    Toast(FStartupNote);
    FStartupNote := '';
  end;
{$IFDEF DEBUG}
  if (ParamCount >= 2) and (ParamStr(1) = '--dev') then
    DevRun(ParamStr(2));
{$ENDIF}
end;

destructor TMainForm.Destroy;
begin
  FShuttingDown := True;
  FSonarJob := nil;              // a thread acaba sozinha
  FProject.StopWatch;
  FPlanView.Free;
  FPlan.Free;
  FScan.Free;
  FHistory.Free;
  FState.Free;
  FSettings.Free;
  FSonar.Free;
  inherited;
end;

procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  FShuttingDown := True;
  FProject.StopWatch;
  FProject.InvalidateScans;
  SaveAll;
end;

{ ---------------------------------------------------------------- construcao da UI }

procedure TMainForm.BuildUI;
begin
  FRail := TCMPanel.Create(Self);
  FRail.Parent := Self;
  FRail.Align := TAlignLayout.Left;
  FRail.Width := 88;
  FRail.Role := prSurface;
  FRail.Radius := 0;
  FRail.Bordered := False;
  BuildRail;

  FContent := TCMControl.Create(Self);
  FContent.Parent := Self;
  FContent.Align := TAlignLayout.Client;
  FContent.Padding.Rect := TRectF.Create(28, 0, 28, 24);

  BuildHeader;

  FPages := TCMControl.Create(Self);
  FPages.Parent := FContent;
  FPages.Align := TAlignLayout.Client;

  FProject := TProjectPage.Create(Self, FPages, Self);
  FMap := TMapPage.Create(Self, FPages, Self);
  FCk := TChecklistPage.Create(Self, FPages, Self);
  FDashboard := TDashboardPage.Create(Self, FPages, Self);
  FGraph := TGraphPage.Create(Self, FPages, Self);
  FSbom := TSbomPage.Create(Self, FPages, Self);
  FClasses := TClassesPage.Create(Self, FPages, Self);
  FCode := TCodePage.Create(Self, FPages, Self);
  FAppearance := TAppearancePage.Create(Self, FPages, Self);
  FAbout := TAboutPage.Create(Self, FPages, Self);
  FMap.List.OnOpenCode := OpenCode;
  FCk.List.OnOpenCode := OpenCode;
  FPageBox[pgProject] := FProject;
  FPageBox[pgMap] := FMap;
  FPageBox[pgChecklist] := FCk;
  FPageBox[pgDashboard] := FDashboard;
  FPageBox[pgGraph] := FGraph;
  FPageBox[pgSbom] := FSbom;
  FPageBox[pgClasses] := FClasses;
  FPageBox[pgCode] := FCode;
  FPageBox[pgAppearance] := FAppearance;
  FPageBox[pgAbout] := FAbout;

  FToast := TCMToast.Create(Self);
  FToast.Parent := FContent;   // o toast posiciona-se em relacao a um TControl
end;

procedure TMainForm.BuildRail;
const
  Icons: array[TPage] of TIconKind = (icDashboard, icMap, icChecklist, icChart, icGraph, icCode, icPalette, icInfo, icBox, icClasses);
  NavOrder: array[0..9] of TPage = (pgProject, pgMap, pgGraph, pgClasses, pgSbom, pgCode, pgChecklist, pgDashboard, pgAppearance, pgAbout);
var
  P: TPage;
  K: Integer;
  Logo: TCMLogo;
  Line: TCMPanel;
  Names: array[TPage] of string;
begin
  Names[pgProject] := Tr('Projeto');
  Names[pgMap] := Tr('Mapa');
  Names[pgChecklist] := Tr('Checklist');
  Names[pgDashboard] := Tr('Painel');
  Names[pgGraph] := Tr('Grafo');
  Names[pgSbom] := Tr('SBOM');
  Names[pgClasses] := Tr('Classes');
  Names[pgCode] := Tr('Código');
  Names[pgAppearance] := Tr('Aspeto');
  Names[pgAbout] := Tr('Acerca');
  Line := TCMPanel.Create(Self);
  Line.Parent := FRail;
  Line.Align := TAlignLayout.Right;
  Line.Width := 1;
  Line.Radius := 0;
  Line.Bordered := False;
  Line.Role := prSurface2;

  Logo := TCMLogo.Create(Self);
  Logo.Parent := FRail;
  Logo.Align := TAlignLayout.Top;
  Logo.Height := 40;
  Logo.Margins.Top := 20;
  Logo.Margins.Bottom := 14;

  for K := Low(NavOrder) to High(NavOrder) do
  begin
    P := NavOrder[K];
    FNav[P] := TCMNavButton.Create(Self);
    FNav[P].Parent := FRail;
    FNav[P].Align := TAlignLayout.Top;
    FNav[P].Text := Names[P];
    FNav[P].Icon := Icons[P];
    FNav[P].Tag := Ord(P);
    FNav[P].OnClick := NavClick;
    FNav[P].Margins.Rect := TRectF.Create(8, 0, 8, 6);
  end;

  FThemeBtn := TCMButton.MakeIcon(FRail, icMoon, ThemeClick, Tr('Alternar entre tema claro e escuro'));
  FThemeBtn.Align := TAlignLayout.Bottom;
  FThemeBtn.Height := 44;
  FThemeBtn.Margins.Rect := TRectF.Create(20, 0, 20, 20);
  FitRail;
end;

// os botoes com nome precisam do logotipo (20 + 40 + 14), de 62 + 6 cada e do botao do tema (44 + 20); numa janela mais
// baixa (o minimo e 640) ficam so com o icone e o nome passa para a dica, em vez de os ultimos desaparecerem por baixo
// do botao do tema
procedure TMainForm.FitRail;
var
  P: TPage;
  Compact: Boolean;
begin
  Compact := ClientHeight < 74 + (Ord(High(TPage)) + 1) * 68 + 64;
  for P := Low(TPage) to High(TPage) do
    if FNav[P] <> nil then
    begin
      FNav[P].Height := IfThen(Compact, 44, 62);
      FNav[P].Margins.Bottom := IfThen(Compact, 2, 6);
      FNav[P].Hint := IfThen(Compact, FNav[P].Text, '');
      FNav[P].ShowHint := Compact;
    end;
end;

procedure TMainForm.Resize;
begin
  inherited;
  FitRail;
end;

procedure TMainForm.BuildHeader;
begin
  FHeader := TCMControl.Create(Self);
  FHeader.Parent := FContent;
  FHeader.Align := TAlignLayout.Top;
  FHeader.Height := 96;

  FBadge := TCMPanel.Create(Self);
  FBadge.Parent := FHeader;
  FBadge.Align := TAlignLayout.Right;
  FBadge.Width := 250;
  FBadge.Height := 34;
  FBadge.Role := prAccentSoft;
  FBadge.Radius := 17;
  FBadge.Margins.Top := 34;
  FBadge.Margins.Bottom := 30;
  FBadge.Visible := False;
  FBadgeLabel := TCMLabel.Make(FBadge, ProjectFinalizedTitle, 11, True, lcAccentStrong, True);
  FBadgeLabel.Align := TAlignLayout.Client;
  FBadgeLabel.HAlign := TTextAlign.Center;

  // as alturas acompanham a escala do texto (Aspeto): a 125% o titulo ja nao cabia nos 38 px
  FTitle := TCMLabel.Make(FHeader, Tr('Projeto'), 26, True);
  FTitle.Align := TAlignLayout.Top;
  FTitle.Height := Ceil(38 * TextScale);
  FTitle.Margins.Top := 26;
  FSubtitle := TCMLabel.Make(FHeader, '', 13, False, lcDim);
  FSubtitle.Align := TAlignLayout.Top;
  FSubtitle.Height := Ceil(22 * TextScale);
  FHeader.Height := 26 + FTitle.Height + FSubtitle.Height + 10;
end;

{ ---------------------------------------------------------------- tema e navegacao }

procedure TMainForm.ApplyTheme;
begin
  Fill.Kind := TBrushKind.Solid;
  Fill.Color := Pal.Bg;
  if ThemeMode = tmDark then
    FThemeBtn.Icon := icSun
  else
    FThemeBtn.Icon := icMoon;
  FProject.ApplyTheme;
  FMap.ApplyTheme;
  FCk.ApplyTheme;
  FDashboard.ApplyTheme;
  FGraph.ApplyTheme;
  FSbom.ApplyTheme;
  FClasses.ApplyTheme;
  FCode.ApplyTheme;
  FAppearance.ApplyTheme;
  FAbout.ApplyTheme;
  ApplyTitleBarTheme(Self);
  Invalidate;
end;

procedure TMainForm.DoShow;
begin
  inherited;
  ApplyTitleBarTheme(Self);
end;

procedure TMainForm.ThemeClick(Sender: TObject);
begin
  if ThemeMode = tmDark then
  begin
    SetThemeMode(tmLight);
    FSettings.Theme := 'light';
  end
  else
  begin
    SetThemeMode(tmDark);
    FSettings.Theme := 'dark';
  end;
  MarkSettingsDirty;
  ApplyTheme;
end;

procedure TMainForm.NavClick(Sender: TObject);
begin
  ShowPage(TPage(TFmxObject(Sender).Tag));
end;

function TMainForm.ActiveList: TCMTreeList;
begin
  case FPage of
    pgMap: Result := FMap.List;
    pgChecklist: Result := FCk.List;
  else
    Result := nil;
  end;
end;

procedure TMainForm.ShowPage(APage: TPage);
var
  P: TPage;
begin
  FPage := APage;
  for P := Low(TPage) to High(TPage) do
  begin
    FPageBox[P].Visible := P = APage;
    FNav[P].Selected := P = APage;
  end;
  if ActiveList <> nil then
    ActiveList.Refresh;      // as duas vistas partilham o progresso (Compila/Sonar)
  if APage = pgDashboard then
    FDashboard.Activate;
  if APage = pgGraph then
    FGraph.Activate;
  if APage = pgSbom then
    FSbom.Activate;
  if APage = pgClasses then
    FClasses.Activate;
  if APage = pgCode then
    FCode.Activate;
  if APage = pgAppearance then
    FAppearance.Activate;
  if APage = pgAbout then
    FAbout.Activate;
  UpdateHeader;
end;

procedure TMainForm.AppearanceChanged(ARebuild: Boolean);
begin
  if ARebuild then
    TThread.ForceQueue(nil,
      procedure
      begin
        if not FShuttingDown then
          RebuildUI(Tr('Aspeto atualizado'));
      end)
  else
  begin
    ApplyAppearance(AppearanceFromSettings(FSettings));
    ApplyTheme;
  end;
end;

procedure TMainForm.OpenCode(AUnit: TUnitInfo; AMethodIndex: Integer);
begin
  if FCode.OpenUnit(AUnit, AMethodIndex) then
    ShowPage(pgCode);
end;

procedure TMainForm.OpenCodeAt(AUnit: TUnitInfo; ALine: Integer);
begin
  if FCode.OpenUnitAt(AUnit, ALine) then
    ShowPage(pgCode);
end;

procedure TMainForm.Toast(const AText: string);
begin
  if Visible then
    FToast.ShowText(AText)
  else
  begin
    // ainda no arranque: a janela não tem a geometria final, o aviso ficaria fora do sítio
    FPendingToast := AText;
    FToastTimer.Enabled := True;
  end;
end;

procedure TMainForm.SetLanguage(ALang: TLang);
begin
  if ALang = CurrentLang then
    Exit;
  SetLang(ALang);
  FSettings.Language := LangCodes[ALang];
  MarkSettingsDirty;
  // o botao que pediu a troca vive na interface que vai ser reconstruida: adia para depois do seu evento
  TThread.ForceQueue(nil,
    procedure
    begin
      if not FShuttingDown then
        RebuildUI(TrF('Idioma: %s', [LangNames[CurrentLang]]));
    end);
end;

// refaz a interface no idioma activo; o projeto aberto volta a ser carregado e analisado
procedure TMainForm.RebuildUI(const AMessage: string);
var
  Page: TPage;
  Profile: TProjectProfile;
begin
  Page := FPage;
  Profile := FProfile;
  SaveAll;
  FProject.CancelScan;
  FProject.StopWatch;
  FSonarJob := nil;
  FSonarTimer.Enabled := False;
  FMap.List.SetSonar(nil);
  FCk.List.SetSonar(nil);
  FToast.Free;
  FRail.Free;
  FContent.Free;
  BuildUI;
  ApplyTheme;
  ShowPage(Page);
  FProject.RefreshProjectList;
  if Profile <> nil then
    SelectProject(Profile)
  else if FSettings.Projects.Count = 0 then
    FProject.NewProject;
  Toast(AMessage);
end;

procedure TMainForm.ToastTick(Sender: TObject);
begin
  FToastTimer.Enabled := False;
  if FPendingToast <> '' then
    FToast.ShowText(FPendingToast);
  FPendingToast := '';
end;

{ ---------------------------------------------------------------- IPageHost: estado partilhado }

function TMainForm.GetAppSettings: TAppSettings;
begin
  Result := FSettings;
end;

function TMainForm.GetCurrentProfile: TProjectProfile;
begin
  Result := FProfile;
end;

function TMainForm.GetCurrentScan: TProjectScan;
begin
  Result := FScan;
end;

function TMainForm.GetCurrentState: TProgressState;
begin
  Result := FState;
end;

function TMainForm.GetCurrentHistory: THistory;
begin
  Result := FHistory;
end;

function TMainForm.GetHasPlan: Boolean;
begin
  Result := FPlanView <> nil;
end;

function TMainForm.GetPlanSummary: TPlanSummary;
begin
  Result := FPlanSummary;
end;

function TMainForm.GetCurrentPlanView: TProjectScan;
begin
  Result := FPlanView;
end;

function TMainForm.GetCurrentSonar: TSonarSnapshot;
begin
  Result := FSonar;
end;

function TMainForm.GetSonarBusy: Boolean;
begin
  Result := FSonarJob <> nil;
end;

function TMainForm.GetSonarMessage: string;
begin
  Result := FSonarMessage;
end;

// o SonarQube e opcional: so se usa se o utilizador o activou, deu o endereco e o projecto tem chave
function TMainForm.SonarConfig(out AConfig: TSonarConfig): Boolean;
begin
  AConfig := Default(TSonarConfig);
  Result := FSettings.SonarEnabled and (FProfile <> nil) and (Trim(FProfile.SonarKey) <> '');
  if not Result then
    Exit;
  AConfig.Url := FSettings.SonarUrl;
  AConfig.Token := UnprotectText(FSettings.SonarTokenCipher);
  AConfig.ProjectKey := Trim(FProfile.SonarKey);
  Result := SonarMissing(AConfig) = '';
end;

// troca o resultado da consulta; as listas deixam de apontar para o antigo antes de ele ser libertado
procedure TMainForm.SetSonar(ASnapshot: TSonarSnapshot; const AMessage: string);
begin
  FMap.List.SetSonar(nil);
  FCk.List.SetSonar(nil);
  FSonar.Free;
  FSonar := ASnapshot;
  FSonarMessage := AMessage;
  FMap.List.SetSonar(FSonar);
  FCk.List.SetSonar(FSonar);
  FCk.ShowSonar;
  FMap.ShowSonar;
  FDashboard.SonarChanged;
  FCode.SonarChanged;
end;

procedure TMainForm.RequestSonarRefresh;
var
  Config: TSonarConfig;
begin
  FSonarJob := nil;              // um pedido anterior ainda a decorrer fica sem efeito
  FSonarTimer.Enabled := False;
  if not SonarConfig(Config) then
  begin
    SetSonar(nil, '');
    Exit;
  end;
  FSonarMessage := Tr('A consultar o SonarQube…');
  FSonarJob := StartSonarFetch(Config);
  FSonarTimer.Enabled := True;
  FCk.ShowSonar;
end;

procedure TMainForm.SonarTick(Sender: TObject);
var
  Job: ISonarJob;
begin
  if FSonarJob = nil then
  begin
    FSonarTimer.Enabled := False;
    Exit;
  end;
  if not FSonarJob.Done then
    Exit;
  FSonarTimer.Enabled := False;
  Job := FSonarJob;
  FSonarJob := nil;
  if Job.Success then
    SetSonar(Job.TakeSnapshot, '')
  else
    SetSonar(nil, Job.Message);
end;

// o que o Mapa mostra: a vista cruzada com o plano, ou a analise do codigo
function TMainForm.MapScan: TProjectScan;
begin
  if FPlanView <> nil then
    Result := FPlanView
  else
    Result := FScan;
end;

// reconstroi a vista cruzada; devolve a anterior para quem chama a libertar depois de as listas
// deixarem de a usar
function TMainForm.SwapPlanView: TProjectScan;
begin
  Result := FPlanView;
  FPlanView := nil;
  FPlanSummary := Default(TPlanSummary);
  if (FScan <> nil) and (FPlan <> nil) then
    FPlanView := MergePlan(FScan, FPlan, FPlanSummary);
end;

function TMainForm.GetShuttingDown: Boolean;
begin
  Result := FShuttingDown;
end;

{ ---------------------------------------------------------------- persistencia }

procedure TMainForm.MarkStateDirty;
begin
  FDirtyState := True;
  FSaveTimer.Enabled := False;
  FSaveTimer.Enabled := True;
end;

procedure TMainForm.MarkSettingsDirty;
begin
  FDirtySettings := True;
  FSaveTimer.Enabled := False;
  FSaveTimer.Enabled := True;
end;

// regista o dia de hoje no historico (so marca para guardar se os valores mudaram)
procedure TMainForm.CaptureHistory(const St: TStats);
begin
  if (FProfile = nil) or (St.Files = 0) then
    Exit;
  if FHistory.Capture(TSnapshot.FromStats(DayText(Date), St)) then
  begin
    FDirtyHistory := True;
    FSaveTimer.Enabled := False;
    FSaveTimer.Enabled := True;
  end;
end;

procedure TMainForm.SaveTick(Sender: TObject);
begin
  SaveAll;
end;

procedure TMainForm.SaveAll;
begin
  FSaveTimer.Enabled := False;
  try
    if FDirtySettings then
    begin
      FSettings.Save;
      FDirtySettings := False;
    end;
    if FDirtyState and (FProfile <> nil) then
    begin
      FState.SaveToFile(ProgressFileFor(FProfile.Id));
      FDirtyState := False;
    end;
    if FDirtyHistory and (FProfile <> nil) then
    begin
      FHistory.SaveToFile(HistoryFileFor(FProfile.Id));
      FDirtyHistory := False;
    end;
  except
    on E: Exception do
      Toast(Tr('Não foi possível guardar: ') + E.Message);
  end;
end;

{ ---------------------------------------------------------------- projecto activo e analise }

procedure TMainForm.SelectProject(AProfile: TProjectProfile);
var
  F, Warn: string;
begin
  SaveAll;                       // guarda o progresso do projecto que estava aberto
  FProject.CancelScan;           // descarta qualquer analise ainda a decorrer
  FProfile := AProfile;
  FSettings.ActiveProjectId := AProfile.Id;
  MarkSettingsDirty;

  Warn := '';
  FState.Clear;
  F := ProgressFileFor(AProfile.Id);
  if DataFileExists(F) then
    try
      FState.LoadStored(F);
      if FState.RecoveredFromBackup then
        Warn := Tr('O progresso estava danificado: foi recuperado da cópia de segurança.');
    except
      on E: Exception do
      begin
        FState.Clear;
        Warn := ReadFailure(Tr('o progresso guardado'), E);
      end;
    end;

  FHistory.Clear;
  FDirtyHistory := False;
  F := HistoryFileFor(AProfile.Id);
  if DataFileExists(F) then
    try
      FHistory.LoadFromFile(F);
      if FHistory.RecoveredFromBackup and (Warn = '') then
        Warn := Tr('O histórico estava danificado: foi recuperado da cópia de segurança.');
    except
      on E: Exception do
      begin
        FHistory.Clear;
        if Warn = '' then
          Warn := ReadFailure(Tr('o histórico guardado'), E);
      end;
    end;

  FProject.LoadFields(AProfile);
  FCk.CloseNote(nil);
  BindScan(nil, nil);
  FProject.ResetStatus;
  FProject.RefreshProjectList;
  UpdateHeader;

  // analisa ao abrir: a pasta de codigo, a cache do repositorio do GitHub (sem ir a rede), ou so o
  // documento do plano quando nao ha pasta
  if ((AProfile.RepoUrl <> '') and TDirectory.Exists(TPath.Combine(RepoCacheDir(AProfile.Id), '.git'))) or
     ((AProfile.RootPath <> '') and TDirectory.Exists(AProfile.RootPath)) or
     ((AProfile.RootPath = '') and (AProfile.PlanPath <> '') and TFile.Exists(AProfile.PlanPath)) then
    FProject.StartScan;
  if FStartupNote <> '' then
  begin
    Warn := FStartupNote;         // as definições danificadas têm prioridade sobre o aviso do projecto
    FStartupNote := '';
  end;
  if Warn <> '' then
    Toast(Warn);
end;

procedure TMainForm.DetachProfile;
begin
  FProfile := nil;
  FDirtyState := False;
  FDirtyHistory := False;
  FHistory.Clear;
end;

procedure TMainForm.BindScan(AScan, APlan: TProjectScan);
var
  Old, OldPlan, OldView: TProjectScan;
begin
  FProject.StopWatch;            // o vigia e da analise anterior (a pasta pode ter mudado)
  Old := FScan;
  OldPlan := FPlan;
  FScan := AScan;
  FPlan := APlan;
  if (Old = nil) or (AScan = nil) or not SameText(Old.Root, AScan.Root) then
    FCode.Reset;                 // outro projecto: os separadores de codigo abertos deixam de valer
  // progresso guardado antes de os metodos passarem a ter chave qualificada (TFoo.Bar)
  if (FScan <> nil) and MigrateMethodKeys(FScan, FState) then
    MarkStateDirty;
  OldView := SwapPlanView;
  FMap.List.LoadData(MapScan, FState);
  FCk.List.LoadData(FScan, FState);
  OldView.Free;
  OldPlan.Free;
  Old.Free;
  FCk.RebuildChips;
  FCk.RequestGitRefresh;
  RequestSonarRefresh;
  FGraph.Invalidate;
  FSbom.Invalidate;
  FClasses.Invalidate;
  if FPage = pgGraph then
    FGraph.Activate;
  if FPage = pgSbom then
    FSbom.Activate;
  if FPage = pgClasses then
    FClasses.Activate;
  UpdateAll;
  UpdateHeader;
  if FScan <> nil then
    FProject.StartWatch;
end;

procedure TMainForm.RefreshAllLists;
begin
  FMap.List.Refresh;
  FCk.List.Refresh;
end;

// reflecte nas duas vistas o que mudou na analise, sem perder scroll nem pastas abertas
procedure TMainForm.ScanChangesApplied(const AFlashKeys: TArray<string>);
var
  OldView: TProjectScan;
begin
  if FScan <> nil then
    FCk.CloseNoteIfRemoved(FScan);
  OldView := SwapPlanView;
  FMap.List.UseScan(MapScan);
  FMap.List.ReloadKeepView;
  FCk.List.ReloadKeepView;
  FMap.List.MarkChanged(AFlashKeys);
  FCk.List.MarkChanged(AFlashKeys);
  OldView.Free;
  FCk.RebuildChips;
  FCk.RequestGitRefresh;
  FGraph.Invalidate;
  FSbom.Invalidate;
  FClasses.Invalidate;
  if FPage = pgGraph then
    FGraph.Activate;
  if FPage = pgSbom then
    FSbom.Activate;
  if FPage = pgClasses then
    FClasses.Activate;
  UpdateAll;
  UpdateHeader;
end;

{ ---------------------------------------------------------------- estatisticas e cabecalho }

procedure TMainForm.UpdateAll;
var
  St: TStats;
begin
  if FScan = nil then
  begin
    FProject.ClearStats;
    FMap.ClearStats;
    FCk.ClearStats;
    FDashboard.ClearStats;
    Exit;
  end;
  St := ComputeStats(FScan, FState);
  CaptureHistory(St);
  FProject.ShowStats(St);
  FMap.ShowStats(St);
  FCk.ShowStats(St);
  FDashboard.ShowStats(St);
end;

procedure TMainForm.UpdateHeader;
var
  Info: string;
begin
  case FPage of
    pgProject:
      begin
        FTitle.Text := Tr('Projeto');
        FSubtitle.Text := Tr('Configure o projeto, analise o código-fonte e exporte as páginas HTML.');
      end;
    pgAbout:
      begin
        FTitle.Text := Tr('Acerca do CodeManager');
        FSubtitle.Text := Tr('A versão, o sistema e as ligações úteis.');
      end;
    pgAppearance:
      begin
        FTitle.Text := Tr('Aspeto');
        FSubtitle.Text := Tr('Cor de destaque, fontes e tamanho do texto. As escolhas são só tuas.');
      end;
    pgMap, pgChecklist, pgDashboard, pgGraph, pgCode, pgSbom, pgClasses:
      begin
        case FPage of
          pgMap: FTitle.Text := Tr('Mapa de código');
          pgChecklist: FTitle.Text := Tr('Checklist de código');
          pgGraph: FTitle.Text := Tr('Grafo de dependências');
          pgSbom: FTitle.Text := Tr('SBOM: lista de materiais de software');
          pgClasses: FTitle.Text := Tr('Classes e herança');
          pgCode: FTitle.Text := Tr('Código-fonte');
        else
          FTitle.Text := Tr('Painel');
        end;
        if (FProfile <> nil) and (FScan <> nil) then
          Info := Format(Tr('%s  ·  %d ficheiros  ·  %d métodos'), [FProfile.Name, FScan.Units.Count, FScan.TotalMethods])
        else if FProfile <> nil then
          Info := FProfile.Name + Tr('  ·  ainda sem análise (separador Projeto)')
        else
          Info := '';
        FSubtitle.Text := Info;
      end;
  end;
  if (FProfile <> nil) and FProfile.Finalized then
  begin
    FBadgeLabel.Text := ProjectFinalizedTitle + '  ·  ' + FProfile.FinalizedAt;
    FBadge.Width := MeasureText(FBadgeLabel.Text, 11, MonoFont, [TFontStyle.fsBold]) + 40;
    FBadge.Visible := True;
  end
  else
    FBadge.Visible := False;
  FProject.UpdateFinalizeButton;
end;

{ ---------------------------------------------------------------- exportacao HTML }

function TMainForm.ExportMapHtml(AQuiet: Boolean): Boolean;
begin
  Result := FProject.ExportMap(AQuiet);
end;

procedure TMainForm.ExportChecklistHtml;
begin
  FProject.ExportChecklist;
end;

{$IFDEF DEBUG}
// sonardemo - enche o SonarQube com dados INVENTADOS (so para as imagens da documentacao e para testar a interface):
// medidas por ficheiro e do projecto, problemas em linhas do codigo e hotspots
procedure TMainForm.DevSonarDemo;
const
  Msgs: array[0..4] of string = (
    'Remove this unused local variable.', 'Refactor this method to reduce its Cognitive Complexity from 22 to the 15 allowed.',
    'Possible nil dereference: check the result before using it.', 'Add a nested comment explaining why this method is empty.',
    'Rename this identifier to match the naming convention.');
  Rules: array[0..4] of string = ('delphi:UnusedVariable', 'delphi:CognitiveComplexity', 'delphi:NilDereference',
    'delphi:EmptyMethod', 'delphi:NamingConvention');
  Kinds: array[0..4] of string = ('CODE_SMELL', 'CODE_SMELL', 'BUG', 'CODE_SMELL', 'CODE_SMELL');
  Sevs: array[0..4] of TSonarSeverity = (ssMinor, ssCritical, ssBlocker, ssMajor, ssInfo);
var
  Snap: TSonarSnapshot;
  U: TUnitInfo;
  M: TMethodInfo;
  F: TSonarFile;
  Issue: TSonarIssue;
  Spot: TSonarHotspot;
  P: TSonarProject;
  H, K, Count, Lines, Complexity: Integer;
  Full: string;
begin
  if FScan = nil then
    Exit;
  Snap := TSonarSnapshot.Create;
  Snap.ProjectKey := 'CodeManager';
  Snap.GateStatus := 'OK';
  P := NewSonarProject;
  for U in FScan.Units do
  begin
    Full := TPath.Combine(FScan.Root, U.Path.Replace('/', PathDelim));
    if TFile.Exists(Full) then
      Count := Length(TFile.ReadAllLines(Full))
    else
      Count := 100;
    Lines := 0;
    Complexity := 0;
    for M in U.Methods do
    begin
      Inc(Lines, M.Lines);
      Inc(Complexity, M.Complexity);
    end;
    // um numero estavel por ficheiro (nao muda de captura para captura)
    H := 7;
    for K := 1 to Length(U.Path) do
      H := (H * 31 + Ord(U.Path[K])) and $7FFFFFFF;
    F := NewSonarFile(U.Path);
    F.Lines := Max(1, Lines);
    F.Complexity := Complexity;
    F.Cognitive := Complexity + (H mod 15);
    if H mod 4 <> 0 then
      F.Coverage := 20 + (H mod 75);
    F.DupDensity := (H mod 60) / 10;
    F.DebtMin := (H mod 35) * 15;
    F.Bugs := Ord(H mod 11 = 0);
    F.Vulns := Ord(H mod 17 = 0);
    F.Smells := H mod 6;
    F.Hotspots := Ord(H mod 13 = 0);
    Snap.AddFile(U.Path, F.Lines);
    Snap.SetFileMeasures(U.Path, F);
    for K := 0 to (H mod 5) - 1 do
    begin
      Issue := Default(TSonarIssue);
      Issue.Line := 8 + ((H div (K + 3)) mod Max(1, Count - 12));
      Issue.Severity := Sevs[(H + K) mod 5];
      Issue.Kind := Kinds[(H + K) mod 5];
      Issue.Rule := Rules[(H + K) mod 5];
      Issue.Message := Msgs[(H + K) mod 5];
      Snap.AddIssue(U.Path, Issue);
    end;
    if H mod 13 = 0 then
    begin
      Spot := Default(TSonarHotspot);
      Spot.Line := 10 + (H mod Max(1, Count - 14));
      Spot.Probability := 'MEDIUM';
      Spot.Message := 'Make sure that this file operation is safe.';
      Snap.AddHotspot(U.Path, Spot);
    end;
    Inc(P.Lines, F.Lines);
    Inc(P.DebtMin, F.DebtMin);
    Inc(P.Bugs, F.Bugs);
    Inc(P.Vulns, F.Vulns);
    Inc(P.Smells, F.Smells);
    Inc(P.Hotspots, F.Hotspots);
    Inc(P.Complexity, F.Complexity);
    Inc(P.Cognitive, F.Cognitive);
  end;
  P.Coverage := 61.3;
  P.DupDensity := 2.4;
  P.ReliabilityRating := 2;
  P.SecurityRating := 1;
  P.MaintainabilityRating := 1;
  P.ReviewRating := 3;
  P.Known := True;
  Snap.Project := P;
  Snap.FetchedAt := Now;
  SetSonar(Snap, '');
end;

// code:caminho[#metodo] - abre o codigo de uma unit (e o metodo, pelo nome) na pagina Codigo
procedure TMainForm.DevOpenCode(const AArg: string);
var
  Path, MethodName: string;
  P, I: Integer;
  U: TUnitInfo;
begin
  P := AArg.IndexOf('#');
  if P >= 0 then
  begin
    Path := AArg.Substring(0, P);
    MethodName := AArg.Substring(P + 1);
  end
  else
    Path := AArg;
  if FScan = nil then
    Exit;
  for U in FScan.Units do
    if SameText(U.Path, Path) then
    begin
      I := -1;
      if MethodName <> '' then
        for P := 0 to High(U.Methods) do
          if SameText(U.Methods[P].Name, MethodName) then
            I := P;
      OpenCode(U, I);
      TFile.AppendAllText('dev.log', Format('codigo=%s tabs=%d linha=%d%s', [FCode.ActivePath, FCode.TabCount, FCode.MarkedLine, sLineBreak]));
      Exit;
    end;
end;

procedure TMainForm.DevRun(const AScript: string);
var
  S: string;
begin
  FDevQueue := TStringList.Create;
  for S in AScript.Split([';']) do
    if Trim(S) <> '' then
      FDevQueue.Add(Trim(S));
  FDevTimer := TTimer.Create(Self);
  FDevTimer.Interval := 250;
  FDevTimer.OnTimer := DevTick;
  FDevTimer.Enabled := True;
end;

procedure TMainForm.DevTick(Sender: TObject);
var
  Cmd: string;
begin
  if FDevWait > 0 then
  begin
    Dec(FDevWait);
    Exit;
  end;
  if FDevQueue.Count = 0 then
    Exit;
  Cmd := FDevQueue[0];
  FDevQueue.Delete(0);
  try
    DevExec(Cmd);
    TFile.AppendAllText('dev.log', 'ok   ' + Cmd + sLineBreak);
  except
    on E: Exception do
      TFile.AppendAllText('dev.log', 'ERRO ' + Cmd + ' -> ' + E.ClassName + ': ' + E.Message + sLineBreak);
  end;
end;

procedure TMainForm.DevPrintPreview(APage, ADpi: Integer; ALandscape: Boolean; const AFile: string);
var
  Bmp: FMX.Graphics.TBitmap;
  Doc: TStructureDoc;
  W, H, T: Integer;
begin
  if FScan = nil then
    raise Exception.Create('sem analise');
  W := Round(8.27 * ADpi);
  H := Round(11.69 * ADpi);
  if ALandscape then
  begin
    T := W;
    W := H;
    H := T;
  end;
  Bmp := FMX.Graphics.TBitmap.Create(W, H);
  try
    Doc := TStructureDoc.Create(Bmp.Canvas, TPageSpec.Make(W, H, ADpi), FProfile, FScan, FState, FMap.ExportOptionsNow);
    try
      Bmp.Canvas.BeginScene;
      try
        Bmp.Canvas.Clear(TAlphaColors.White);
        Doc.DrawPage(Bmp.Canvas, Min(APage, Doc.PageCount - 1));
      finally
        Bmp.Canvas.EndScene;
      end;
      Bmp.SaveToFile(AFile);
      TFile.AppendAllText('dev.log', Format('     paginas=%d colunas=%d%s', [Doc.PageCount, Doc.MaxChars, sLineBreak]));
    finally
      Doc.Free;
    end;
  finally
    Bmp.Free;
  end;
end;

procedure TMainForm.DevExec(const ACmd: string);
var
  Cmd, Arg: string;
  P, I: Integer;
  Parts: TArray<string>;
  X, Y: Single;
  Handled: Boolean;
  G: TDepGraph;
  Bmp: FMX.Graphics.TBitmap;
begin
  P := ACmd.IndexOf(':');
  if P >= 0 then
  begin
    Cmd := Copy(ACmd, 1, P);
    Arg := Copy(ACmd, P + 2, MaxInt);
  end
  else
  begin
    Cmd := ACmd;
    Arg := '';
  end;
  if Cmd = 'wait' then
    FDevWait := Round(StrToFloat(Arg, TFormatSettings.Invariant) * 4)
  else if Cmd = 'page' then
    ShowPage(TPage(StrToInt(Arg)))
  else if Cmd = 'search' then
  begin
    case FPage of
      pgMap: FMap.Search.Text := Arg;
      pgSbom: FSbom.Search.Text := Arg;
      pgClasses: FClasses.Search.Text := Arg;
    else
      FCk.Search.Text := Arg;
    end;
  end
  else if Cmd = 'theme' then
  begin
    if (Arg = 'dark') <> (ThemeMode = tmDark) then
      ThemeClick(nil);
  end
  else if Cmd = 'size' then
  begin
    // size:largura,altura - redimensiona a area cliente (testar a disposicao em janelas pequenas)
    Parts := Arg.Split([',']);
    ClientWidth := StrToInt(Parts[0]);
    ClientHeight := StrToInt(Parts[1]);
  end
  else if Cmd = 'hint' then
  begin
    // hint:x,y - poe o rato em (x,y) e regista no dev.log a dica que o controlo mostraria
    Parts := Arg.Split([',']);
    X := StrToFloat(Parts[0], TFormatSettings.Invariant);
    Y := StrToFloat(Parts[1], TFormatSettings.Invariant);
    MouseMove([], X, Y);
    case FPage of
      pgMap: TFile.AppendAllText('dev.log', 'dica(mapa)=[' + FMap.List.Hint + ']' + sLineBreak);
      pgChecklist: TFile.AppendAllText('dev.log', 'dica(checklist)=[' + FCk.List.Hint + ']' + sLineBreak);
      pgProject: TFile.AppendAllText('dev.log', 'dica(projeto)=[' + FProject.ProjectsHint + ']' + sLineBreak);
    end;
  end
  else if Cmd = 'toast' then
    Toast(Arg)
  else if Cmd = 'notetext' then
    FCk.NoteIn.Text := Arg
  else if Cmd = 'exportmap' then
    ExportMapHtml(False)
  else if Cmd = 'exportstruct' then
  begin
    // exportstruct:md|txt|csv|json,ficheiro,metodos(0/1),estado(0/1)
    Parts := Arg.Split([',']);
    FMap.ExpMethods.Checked := Parts[2] = '1';
    FMap.ExpProgress.Checked := Parts[3] = '1';
    if (FScan = nil) or not FMap.SaveStructure(TExportFormat(IndexText(Parts[0], ['md', 'txt', 'csv', 'json'])), Parts[1]) then
      raise Exception.Create('exportstruct falhou');
  end
  else if Cmd = 'exportsbom' then
  begin
    // exportsbom:cdx|spdx|html|md,ficheiro - grava o SBOM que a pagina SBOM ja gerou
    Parts := Arg.Split([',']);
    FSbom.WriteExport(IndexText(Parts[0], ['cdx', 'spdx', 'html', 'md']), Parts[1]);
  end
  else if Cmd = 'exportclasses' then
  begin
    // exportclasses:md|csv,ficheiro - grava o relatorio das classes (a pagina Classes constroi a hierarquia ao abrir)
    Parts := Arg.Split([',']);
    FClasses.Activate;
    FClasses.WriteExport(IndexText(Parts[0], ['md', 'csv']), Parts[1]);
  end
  else if Cmd = 'printprev' then
  begin
    // printprev:pagina,dpi,horizontal(0/1),ficheiro.png - desenha uma pagina num bitmap (A4)
    Parts := Arg.Split([',']);
    FMap.ExpMethods.Checked := True;
    DevPrintPreview(StrToInt(Parts[0]), StrToInt(Parts[1]), Parts[2] = '1', Parts[3]);
  end
  else if Cmd = 'printto' then
  begin
    // printto:nome da impressora (ou parte do nome) - imprime sem passar pelo dialogo
    for I := 0 to Printer.Count - 1 do
      if ContainsText(Printer.Printers[I].Title, Arg) then
      begin
        Printer.ActivePrinter := Printer.Printers[I];
        Break;
      end;
    if not ContainsText(Printer.ActivePrinter.Title, Arg) then
      raise Exception.Create('impressora nao encontrada: ' + Arg);
    FMap.PrintNow;
  end
  else if Cmd = 'setproj' then
  begin
    // setproj:nome,pasta raiz,pasta de destino[,plano.md] - preenche o projecto activo e analisa
    Parts := Arg.Split([',']);
    FProject.NameIn.Text := Parts[0];
    FProject.RootIn.Text := Parts[1];
    FProject.OutIn.Text := Parts[2];
    if Length(Parts) > 3 then
      FProject.PlanIn.Text := Parts[3];
    FProject.StartScan;
  end
  else if Cmd = 'watch' then
  begin
    FProject.WatchSwitch.Checked := Arg = '1';
    FProject.WatchSwitchChanged(nil);
  end
  else if Cmd = 'exportck' then
    ExportChecklistHtml
  else if (Cmd = 'exportdeps') or (Cmd = 'exportdepsmd') then
  begin
    if FScan = nil then
      raise Exception.Create('sem analise');
    G := LoadDepGraph(FScan);
    try
      if Cmd = 'exportdeps' then
        SaveDepsReport(Arg, DepsHtml(G, FProfile.Name, FScan.Root))
      else
        SaveDepsReport(Arg, DepsMarkdown(G, FProfile.Name));
    finally
      G.Free;
    end;
  end
  else if Cmd = 'scan' then
    FProject.StartScan(Arg = 'sync')
  else if Cmd = 'finalize' then
    FProject.FinalizeClick(nil)
  else if Cmd = 'select' then
    SelectProject(FSettings.Projects[StrToInt(Arg)])
  else if Cmd = 'code' then
    DevOpenCode(Arg)
  else if Cmd = 'sonardemo' then
    DevSonarDemo
  else if (Cmd = 'click') or (Cmd = 'dblclick') or (Cmd = 'move') then
  begin
    Parts := Arg.Split([',']);
    X := StrToFloat(Parts[0], TFormatSettings.Invariant);
    Y := StrToFloat(Parts[1], TFormatSettings.Invariant);
    MouseMove([], X, Y);
    if (Cmd = 'click') or (Cmd = 'dblclick') then
    begin
      MouseDown(TMouseButton.mbLeft, [ssLeft], X, Y);
      MouseUp(TMouseButton.mbLeft, [], X, Y);
    end;
    if Cmd = 'dblclick' then
    begin
      MouseDown(TMouseButton.mbLeft, [ssLeft, ssDouble], X, Y);
      MouseUp(TMouseButton.mbLeft, [], X, Y);
    end;
  end
  else if Cmd = 'wheel' then
  begin
    Parts := Arg.Split([',']);
    Handled := False;
    MouseMove([], StrToFloat(Parts[0], TFormatSettings.Invariant), StrToFloat(Parts[1], TFormatSettings.Invariant));
    MouseWheel([], StrToInt(Parts[2]), Handled);
  end
  else if Cmd = 'shot' then
  begin
    // compoe a captura a partir dos dois blocos de topo (o TForm nao tem MakeScreenshot)
    Bmp := FMX.Graphics.TBitmap.Create(Round(ClientWidth), Round(ClientHeight));
    try
      if Bmp.Canvas.BeginScene then
        try
          Bmp.Canvas.Clear(Pal.Bg);
          FRail.PaintTo(Bmp.Canvas, TRectF.Create(0, 0, FRail.Width, ClientHeight));
          FContent.PaintTo(Bmp.Canvas, TRectF.Create(FRail.Width, 0, ClientWidth, ClientHeight));
          if FToast.Visible then
            FToast.PaintTo(Bmp.Canvas, TRectF.Create(FToast.AbsoluteRect.Left, FToast.AbsoluteRect.Top,
              FToast.AbsoluteRect.Right, FToast.AbsoluteRect.Bottom));
        finally
          Bmp.Canvas.EndScene;
        end;
      Bmp.SaveToFile(Arg);
    finally
      Bmp.Free;
    end;
  end
  else if Cmd = 'quit' then
    Application.Terminate;
end;
{$ENDIF}

{ ---------------------------------------------------------------- teclado }

procedure TMainForm.KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
var
  Target: TCMInput;
begin
  inherited;
  if KeyChar <> '/' then
    Exit;
  if (Focused <> nil) and (Focused.GetObject is TEdit) then
    Exit;
  case FPage of
    pgMap: Target := FMap.Search;
    pgChecklist: Target := FCk.Search;
    pgGraph: Target := FGraph.Search;
    pgSbom: Target := FSbom.Search;
    pgClasses: Target := FClasses.Search;
  else
    Target := nil;
  end;
  if Target <> nil then
  begin
    Target.Edit.SetFocus;
    KeyChar := #0;
  end;
end;

end.
