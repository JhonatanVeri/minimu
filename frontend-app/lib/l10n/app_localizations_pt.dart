// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonLoading => 'Carregando…';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get prefsOpen => 'Idioma e tema';

  @override
  String get prefsLanguage => 'Idioma';

  @override
  String get prefsTheme => 'Tema';

  @override
  String get prefsLight => 'Claro';

  @override
  String get prefsDark => 'Escuro';

  @override
  String get prefsSystem => 'Sistema';

  @override
  String get prefsSaveError =>
      'Não foi possível salvar sua preferência. Ela foi aplicada somente neste dispositivo.';

  @override
  String get authLogoAlt => 'MINIMU';

  @override
  String get authImageAlt => 'Ilustração do MINIMU';

  @override
  String get authTagline => 'Plataforma acadêmica institucional';

  @override
  String get authBackToLogin => 'Voltar ao login';

  @override
  String get authFieldsEmail => 'E-mail';

  @override
  String get authFieldsEmailPlaceholder => 'voce@escola.edu';

  @override
  String get authFieldsPassword => 'Senha';

  @override
  String get authFieldsPasswordPlaceholder => 'Sua senha';

  @override
  String get authFieldsShowPassword => 'Mostrar senha';

  @override
  String get authFieldsHidePassword => 'Ocultar senha';

  @override
  String get authLoginCaption =>
      'Toda a gestão acadêmica da sua escola, em um só lugar.';

  @override
  String get authLoginHeading => 'Bem-vindo de volta';

  @override
  String get authLoginSubheading => 'Entre com sua conta institucional';

  @override
  String get authLoginSubmit => 'Entrar';

  @override
  String get authLoginSubmitting => 'Entrando…';

  @override
  String get authLoginForgot => 'Esqueceu sua senha?';

  @override
  String get authLoginNewSchool => 'Sua escola ainda não usa o MINIMU?';

  @override
  String get authLoginRegister => 'Solicite acesso';

  @override
  String get authLoginFeatureMulti => 'Multi-instituição';

  @override
  String get authLoginFeatureAcademic => 'Gestão acadêmica';

  @override
  String get authLoginFeatureSecure => 'Acesso seguro';

  @override
  String get authOtpHeading => 'Verificação em duas etapas';

  @override
  String get authOtpHint => 'Enviamos um código de 6 dígitos para';

  @override
  String get authOtpYourEmail => 'seu e-mail';

  @override
  String authOtpBoxLabel(int n, int total) {
    return 'Dígito $n de $total';
  }

  @override
  String get authOtpVerify => 'Verificar';

  @override
  String get authOtpVerifying => 'Verificando…';

  @override
  String get authOtpRemaining => 'Tempo restante';

  @override
  String get authOtpExpiring => 'O código está prestes a expirar!';

  @override
  String get authOtpExpired => 'O código expirou. Solicite um novo.';

  @override
  String get authOtpResend => 'Reenviar código';

  @override
  String authOtpResendIn(String time) {
    return 'Reenviar em $time';
  }

  @override
  String get authOtpResending => 'Enviando…';

  @override
  String get authOtpResent => 'Enviamos um novo código para você.';

  @override
  String get authOtpPaste => 'Você pode colar o código completo.';

  @override
  String get authResetCaption => 'Recupere o acesso à sua conta com segurança.';

  @override
  String get authResetRequestHeading => 'Redefinir senha';

  @override
  String get authResetRequestIntro =>
      'Digite seu e-mail e enviaremos um link para criar uma nova senha.';

  @override
  String get authResetSend => 'Enviar link';

  @override
  String get authResetSending => 'Enviando…';

  @override
  String get authResetSentHeading => 'Confira sua caixa de entrada';

  @override
  String get authResetSentBody =>
      'Se o e-mail estiver cadastrado, você receberá um link para redefinir sua senha. Verifique também a pasta de spam.';

  @override
  String get authResetNewHeading => 'Crie sua nova senha';

  @override
  String get authResetNewIntro =>
      'Escolha uma senha segura que você não use em outros lugares.';

  @override
  String get authResetNewPassword => 'Nova senha';

  @override
  String get authResetConfirmPassword => 'Confirmar senha';

  @override
  String get authResetChange => 'Alterar senha';

  @override
  String get authResetChanging => 'Salvando…';

  @override
  String get authResetRuleMin => 'Pelo menos 8 caracteres';

  @override
  String get authResetRuleMix => 'Letras e números';

  @override
  String get authResetRuleMatch => 'As senhas coincidem';

  @override
  String get authResetStrength => 'Segurança';

  @override
  String get authResetStrength0 => 'Muito fraca';

  @override
  String get authResetStrength1 => 'Fraca';

  @override
  String get authResetStrength2 => 'Razoável';

  @override
  String get authResetStrength3 => 'Boa';

  @override
  String get authResetStrength4 => 'Excelente';

  @override
  String get authResetSuccessHeading => 'Tudo pronto!';

  @override
  String get authResetSuccessBody =>
      'Sua senha foi atualizada com sucesso. Levaremos você ao login em alguns segundos.';

  @override
  String get authResetGoLogin => 'Ir para o login';

  @override
  String get authErrorsGeneric =>
      'Ocorreu um erro inesperado. Tente novamente.';

  @override
  String get authErrorsNetwork =>
      'Não conseguimos conectar ao servidor. Verifique sua conexão e tente novamente.';

  @override
  String get authErrorsInvalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String authErrorsAttemptsLeft(int count) {
    return 'E-mail ou senha incorretos. Restam $count tentativas antes de sua conta ser bloqueada.';
  }

  @override
  String get authErrorsAttemptsLeftOne =>
      'E-mail ou senha incorretos. Resta 1 tentativa antes de sua conta ser bloqueada.';

  @override
  String authErrorsLocked(int minutes) {
    return 'Sua conta está bloqueada por $minutes minutos devido a muitas tentativas malsucedidas.';
  }

  @override
  String authErrorsLockedUntil(String time) {
    return 'Sua conta está temporariamente bloqueada. Você poderá tentar novamente em $time.';
  }

  @override
  String get authErrorsLockedTitle => 'Conta temporariamente bloqueada';

  @override
  String get authErrorsInactive =>
      'Sua conta está inativa. Entre em contato com o administrador da sua instituição.';

  @override
  String get authErrorsInvalidOtp => 'O código está incorreto ou expirou.';

  @override
  String get authErrorsEmailRequired => 'Digite seu e-mail.';

  @override
  String get authErrorsEmailInvalid =>
      'Digite um e-mail válido, por exemplo nome@escola.edu.';

  @override
  String get authErrorsPasswordRequired => 'Digite sua senha.';

  @override
  String get authErrorsPasswordMin =>
      'A senha deve ter pelo menos 8 caracteres.';

  @override
  String get authErrorsPasswordsMismatch => 'As senhas não coincidem.';

  @override
  String get authErrorsResetSend =>
      'Não conseguimos enviar o e-mail. Tente novamente mais tarde.';

  @override
  String get authErrorsResetInvalid =>
      'O link é inválido ou expirou. Solicite um novo.';

  @override
  String get authErrorsResendFailed =>
      'Não conseguimos reenviar o código. Tente novamente.';

  @override
  String get navDashboard => 'Painel';

  @override
  String get navStudents => 'Estudantes';

  @override
  String get navTeachers => 'Professores';

  @override
  String get navAcademic => 'Acadêmico';

  @override
  String get navGrades => 'Notas';

  @override
  String get navChat => 'Chat';

  @override
  String get navCalendar => 'Calendário';

  @override
  String get navSettings => 'Configurações';

  @override
  String get navAnalytics => 'Análises';

  @override
  String get navCourses => 'Meus cursos';

  @override
  String get navActivities => 'Atividades';

  @override
  String get navGradebook => 'Avaliações';

  @override
  String get navMyGrades => 'Minhas notas';

  @override
  String get navInstitutions => 'Instituições';

  @override
  String get navRequests => 'Solicitações';

  @override
  String get navUsers => 'Usuários';

  @override
  String get navStaff => 'Equipe';

  @override
  String get navHome => 'Início';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navForum => 'Fórum';

  @override
  String get navSupport => 'Suporte';

  @override
  String get navMore => 'Mais';

  @override
  String get rolesSUPERADMIN => 'Superadministrador';

  @override
  String get rolesRECTOR => 'Diretor';

  @override
  String get rolesADMIN => 'Administrador';

  @override
  String get rolesDIRECTOR => 'Diretor acadêmico';

  @override
  String get rolesTEACHER => 'Professor';

  @override
  String get rolesSTUDENT => 'Estudante';

  @override
  String get rolesPARENT => 'Responsável';

  @override
  String get shellSkipToContent => 'Ir para o conteúdo';

  @override
  String get shellMenuLabel => 'Menu principal';

  @override
  String get shellOpenMenu => 'Abrir menu';

  @override
  String get shellCloseMenu => 'Fechar menu';

  @override
  String get shellCollapse => 'Recolher menu lateral';

  @override
  String get shellExpand => 'Expandir menu lateral';

  @override
  String get shellBreadcrumbs => 'Trilha de navegação';

  @override
  String get shellNotifications => 'Notificações';

  @override
  String get shellNotificationsEmpty => 'Você não tem notificações';

  @override
  String get shellNotificationsError =>
      'Não foi possível carregar as notificações.';

  @override
  String shellNotificationsNew(int count) {
    return '$count novas';
  }

  @override
  String get shellNotificationUSER_CREATED => 'Sua conta foi criada';

  @override
  String get shellNotificationCREDENTIALS_SENT => 'Enviamos suas credenciais';

  @override
  String get shellNotificationGRADE_PUBLISHED => 'Uma nota foi publicada';

  @override
  String get shellNotificationOther => 'Nova notificação';

  @override
  String get shellUserMenu => 'Menu do usuário';

  @override
  String get shellLogout => 'Sair';

  @override
  String get shellDefaultInstitution => 'Minha instituição';

  @override
  String get shellParentNoChildren => 'Sem filhos vinculados';

  @override
  String get shellParentContact => 'Fale com o diretor';

  @override
  String get shellParentNoGrade => 'Sem série';

  @override
  String get shellParentPick => 'Escolher filho';

  @override
  String get shellParentBlockedTitle => 'Acesso indisponível';

  @override
  String get shellParentBlockedBody =>
      'O módulo de pais não está habilitado para esta instituição. Fale com o diretor se achar que isso é um engano.';

  @override
  String get shellLogoutConfirm => 'Tem certeza de que deseja sair?';

  @override
  String get shellMoreSections => 'Mais seções';

  @override
  String get dashboardLoadError => 'Não foi possível carregar os dados.';

  @override
  String get dashboardGoodMorning => 'Bom dia,';

  @override
  String get dashboardGoodAfternoon => 'Boa tarde,';

  @override
  String get dashboardGoodEvening => 'Boa noite,';

  @override
  String get dashboardViewAll => 'Ver todas';

  @override
  String get dashboardView => 'Ver';

  @override
  String get dashboardQuickActions => 'Ações rápidas';

  @override
  String get dashboardNotices => 'Avisos';

  @override
  String get dashboardNoticesEmpty => 'Sem avisos pendentes';

  @override
  String get dashboardRectorSubtitle => 'Resumo da sua instituição';

  @override
  String get dashboardRectorStudents => 'Estudantes';

  @override
  String get dashboardRectorStudentsHint => 'matriculados';

  @override
  String get dashboardRectorTeachers => 'Professores';

  @override
  String get dashboardRectorTeachersHint => 'ativos';

  @override
  String get dashboardRectorSubjects => 'Disciplinas';

  @override
  String get dashboardRectorSubjectsHint => 'cadastradas';

  @override
  String get dashboardRectorGroups => 'Turmas';

  @override
  String get dashboardRectorGroupsHint => 'ativas';

  @override
  String get dashboardRectorActivePeriod => 'Período acadêmico ativo';

  @override
  String get dashboardRectorInProgress => 'Em andamento';

  @override
  String get dashboardRectorNoPeriod => 'Nenhum período definido';

  @override
  String get dashboardRectorQaEnroll => 'Matricular estudante';

  @override
  String get dashboardRectorQaTeacher => 'Cadastrar professor';

  @override
  String get dashboardRectorQaSubjects => 'Gerenciar disciplinas';

  @override
  String get dashboardRectorQaGrades => 'Ver notas';

  @override
  String get dashboardRectorSummary => 'Resumo institucional';

  @override
  String get dashboardRectorTotalPeriods => 'Total de períodos';

  @override
  String get dashboardTeacherSubtitle => 'Seus cursos e atividades';

  @override
  String get dashboardTeacherActiveCourses => 'Cursos ativos';

  @override
  String get dashboardTeacherThisPeriod => 'neste período';

  @override
  String get dashboardTeacherTotalCourses => 'Total de cursos';

  @override
  String get dashboardTeacherAssigned => 'atribuídos';

  @override
  String get dashboardTeacherGroups => 'Turmas';

  @override
  String get dashboardTeacherGroupsHint => 'sob sua responsabilidade';

  @override
  String get dashboardTeacherMyActive => 'Meus cursos ativos';

  @override
  String dashboardTeacherCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cursos',
      one: '# curso',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTeacherNoActive =>
      'Você não tem cursos ativos neste período';

  @override
  String dashboardTeacherGroup(String name) {
    return 'Turma $name';
  }

  @override
  String get dashboardTeacherQaCourses => 'Ver meus cursos';

  @override
  String get dashboardTeacherQaActivity => 'Criar atividade';

  @override
  String get dashboardTeacherQaGrade => 'Lançar nota';

  @override
  String get dashboardTeacherSummary => 'Resumo';

  @override
  String get dashboardStudentSubtitle => 'Seu progresso acadêmico';

  @override
  String get dashboardStudentAverage => 'Média geral';

  @override
  String get dashboardStudentRecorded => 'Notas registradas';

  @override
  String get dashboardStudentGrade => 'Série';

  @override
  String get dashboardStudentGroup => 'Turma';

  @override
  String get dashboardStudentLatest => 'Últimas notas';

  @override
  String get dashboardStudentNoGrades => 'Ainda sem notas';

  @override
  String get dashboardStudentSubjectFallback => 'Disciplina';

  @override
  String get dashboardStudentInfo => 'Minhas informações';

  @override
  String get dashboardStudentDocument => 'Documento';

  @override
  String get dashboardStudentEnrolled => 'Matriculado em';

  @override
  String get dashboardStudentInstitution => 'Instituição';

  @override
  String get dashboardStudentCalendar => 'Calendário acadêmico';

  @override
  String get dashboardStudentCalendarHint =>
      'Consulte eventos e datas importantes';

  @override
  String dashboardParentViewing(String name) {
    return 'Vendo $name';
  }

  @override
  String get dashboardAdminSubtitle => 'Painel de administração global';

  @override
  String get dashboardAdminInstitutions => 'Instituições ativas';

  @override
  String dashboardAdminInstitutionsHint(int count, String suspended) {
    return '$count cadastradas · $suspended suspensas';
  }

  @override
  String get dashboardAdminPending => 'Solicitações pendentes';

  @override
  String get dashboardAdminPendingHint => 'aguardando revisão';

  @override
  String get dashboardAdminApproved => 'Solicitações aprovadas';

  @override
  String dashboardAdminApprovedHint(int count) {
    return '$count rejeitadas';
  }

  @override
  String get dashboardAdminUsers => 'Total de usuários';

  @override
  String dashboardAdminUsersHint(int count) {
    return '$count ativos';
  }

  @override
  String get dashboardAdminRequestsPanel => 'Solicitações de acesso';

  @override
  String get dashboardAdminRejected => 'Rejeitadas';

  @override
  String get dashboardAdminUsersByRole => 'Usuários por perfil';

  @override
  String get dashboardAdminOthers => 'Outros';

  @override
  String get dashboardAdminRecentInstitutions => 'Últimas instituições';

  @override
  String get dashboardAdminNoInstitutions => 'Ainda não há instituições';

  @override
  String get dashboardAdminStatusActive => 'Ativa';

  @override
  String get dashboardAdminStatusSuspended => 'Suspensa';

  @override
  String get dashboardAdminRecentActivity => 'Atividade recente';

  @override
  String get dashboardAdminNoActivity => 'Sem atividade recente';

  @override
  String get dashboardAdminDelivered => 'Entregue';

  @override
  String get dashboardAdminFailed => 'Falha no envio';

  @override
  String get dashboardAppSummary => 'Resumo';

  @override
  String get dashboardAppMyPerformance => 'Meu desempenho';

  @override
  String get dashboardAppMyChildren => 'Meus filhos';

  @override
  String get dashboardAppSystemSummary => 'Resumo do sistema';

  @override
  String get dashboardAppPeriods => 'Períodos acadêmicos';

  @override
  String get dashboardAppAnalyticsStat => 'Análises';

  @override
  String get dashboardAppAnalyticsView => 'Ver';

  @override
  String get dashboardAppMyCourses => 'Meus cursos';

  @override
  String get dashboardAppStudentsStat => 'Estudantes';

  @override
  String get dashboardAppPendingActivities => 'Atividades pendentes de entrega';

  @override
  String get dashboardAppInstitutionsStat => 'Instituições';

  @override
  String get dashboardAppPendingRequests => 'Solicitações pendentes';

  @override
  String get dashboardAppRegisteredUsers => 'Usuários cadastrados';

  @override
  String get dashboardAppContactAdmin =>
      'Fale com o administrador para vincular a conta do seu filho';

  @override
  String get dashboardAppRStaff => 'Corpo docente';

  @override
  String get dashboardAppRStaffSub => 'Gerenciar professores e administrativos';

  @override
  String get dashboardAppRAcademic => 'Gestão acadêmica';

  @override
  String get dashboardAppRAcademicSub => 'Períodos, séries e cursos';

  @override
  String get dashboardAppRGrades => 'Notas';

  @override
  String get dashboardAppRGradesSub => 'Revisar notas e desempenho';

  @override
  String get dashboardAppRAnalytics => 'Análises institucionais';

  @override
  String get dashboardAppRAnalyticsSub =>
      'Estatísticas e relatórios de desempenho';

  @override
  String get dashboardAppRCalendar => 'Calendário institucional';

  @override
  String get dashboardAppRCalendarSub => 'Eventos e datas importantes';

  @override
  String get dashboardAppTCourses => 'Meus cursos';

  @override
  String get dashboardAppTCoursesSub => 'Ver e gerenciar suas turmas';

  @override
  String get dashboardAppTActivities => 'Atividades';

  @override
  String get dashboardAppTActivitiesSub => 'Tarefas, fóruns e avaliações';

  @override
  String get dashboardAppTGrades => 'Avaliações';

  @override
  String get dashboardAppTGradesSub => 'Lançar e revisar notas';

  @override
  String get dashboardAppTForum => 'Fórum';

  @override
  String get dashboardAppTForumSub => 'Discussão com estudantes';

  @override
  String get dashboardAppTCalendar => 'Calendário';

  @override
  String get dashboardAppTCalendarSub => 'Eventos e datas acadêmicas';

  @override
  String get dashboardAppEGrades => 'Minhas notas';

  @override
  String get dashboardAppEGradesSub => 'Ver notas por disciplina';

  @override
  String get dashboardAppEActivities => 'Atividades';

  @override
  String get dashboardAppEActivitiesSub => 'Tarefas e entregas pendentes';

  @override
  String get dashboardAppEForum => 'Fórum';

  @override
  String get dashboardAppEForumSub => 'Discussão dos cursos';

  @override
  String get dashboardAppECalendar => 'Calendário';

  @override
  String get dashboardAppECalendarSub => 'Eventos e datas acadêmicas';

  @override
  String get dashboardAppPGrades => 'Ver notas';

  @override
  String get dashboardAppPGradesSub => 'Notas e desempenho dos seus filhos';

  @override
  String get dashboardAppPActivities => 'Atividades';

  @override
  String get dashboardAppPActivitiesSub =>
      'Tarefas e avaliações dos seus filhos';

  @override
  String get dashboardAppPCalendar => 'Calendário escolar';

  @override
  String get dashboardAppPCalendarSub => 'Eventos, avaliações e datas';

  @override
  String get dashboardAppPChat => 'Chat';

  @override
  String get dashboardAppPChatSub => 'Comunicação com professores';

  @override
  String get dashboardAppSInstitutions => 'Instituições';

  @override
  String get dashboardAppSInstitutionsSub =>
      'Gerenciar todas as instituições cadastradas';

  @override
  String get dashboardAppSRequests => 'Solicitações';

  @override
  String get dashboardAppSRequestsSub =>
      'Aprovar ou rejeitar solicitações de novas instituições';

  @override
  String get dashboardAppSUsers => 'Usuários';

  @override
  String get dashboardAppSUsersSub => 'Ver e criar contas de usuário';

  @override
  String get dashboardAppSSettings => 'Configurações';

  @override
  String get dashboardAppSSettingsSub => 'Ajustes do sistema e do perfil';
}
