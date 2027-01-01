"""
Archivo      : accounts/emails.py
Descripción  : Correos transaccionales (OTP y restablecimiento) en es/en/fr/pt,
               según el idioma guardado en el usuario.
Dependencias : django
"""
# flake8: noqa: E501  (textos de plantilla largos)

from django.core.mail import EmailMultiAlternatives

SUPPORTED_LANGUAGES = ('es', 'en', 'fr', 'pt')
SUPPORTED_THEMES = ('light', 'dark', 'system')
DEFAULT_LANGUAGE = 'es'

_T = {
    'es': {
        'tagline': 'Plataforma Académica Institucional', 'hello': 'Hola',
        'footer': '© 2026 MINIMU · Sistema de Gestión Académica', 'team': 'Equipo MINIMU',
        'otp_subject': 'Tu código de verificación MINIMU',
        'otp_intro': 'Recibimos una solicitud de acceso a tu cuenta. Usa el siguiente código para completar tu inicio de sesión.',
        'otp_label': 'Tu código de acceso', 'otp_valid': 'Válido por', 'otp_minutes': '10 minutos',
        'otp_ignore': 'Si no solicitaste este código, puedes ignorar este mensaje.',
        'otp_warn': 'Nunca compartas este código con nadie.',
        'otp_text': 'Tu código: {code}\n\nExpira en 10 minutos.',
        'ac_subject': 'Activa tu cuenta de MINIMU',
        'ac_intro': 'Se creó tu cuenta en MINIMU. Con este botón eliges tu contraseña; el correo para entrar es este mismo.',
        'ac_button': 'ACTIVAR MI CUENTA',
        'ac_expires': '3 días',
        'ac_text': 'Enlace: {url}\n\nExpira en 3 días.',
        'rs_subject': 'Restablece tu contraseña en MINIMU',
        'rs_intro': 'Recibimos una solicitud para restablecer la contraseña de tu cuenta en MINIMU. Haz clic en el botón para crear una nueva contraseña.',
        'rs_button': 'RESTABLECER CONTRASEÑA', 'rs_copy': 'O copia este enlace',
        'rs_expires': 'Este enlace expira en', 'rs_hour': '1 hora',
        'rs_ignore': 'Si no solicitaste este cambio, puedes ignorar este correo. Tu cuenta permanece segura.',
        'rs_text': 'Enlace: {url}\n\nExpira en 1 hora.',
    },
    'en': {
        'tagline': 'Institutional Academic Platform', 'hello': 'Hello',
        'footer': '© 2026 MINIMU · Academic Management System', 'team': 'The MINIMU Team',
        'otp_subject': 'Your MINIMU verification code',
        'otp_intro': 'We received a request to access your account. Use the code below to complete your sign-in.',
        'otp_label': 'Your access code', 'otp_valid': 'Valid for', 'otp_minutes': '10 minutes',
        'otp_ignore': "If you didn't request this code, you can ignore this message.",
        'otp_warn': 'Never share this code with anyone.',
        'otp_text': 'Your code: {code}\n\nExpires in 10 minutes.',
        'ac_subject': 'Activate your MINIMU account',
        'ac_intro': 'Your MINIMU account has been created. Use this button to choose your password; you sign in with this same email.',
        'ac_button': 'ACTIVATE MY ACCOUNT',
        'ac_expires': '3 days',
        'ac_text': 'Link: {url}\n\nExpires in 3 days.',
        'rs_subject': 'Reset your MINIMU password',
        'rs_intro': 'We received a request to reset the password of your MINIMU account. Click the button to create a new password.',
        'rs_button': 'RESET PASSWORD', 'rs_copy': 'Or copy this link',
        'rs_expires': 'This link expires in', 'rs_hour': '1 hour',
        'rs_ignore': "If you didn't request this change, you can ignore this email. Your account remains secure.",
        'rs_text': 'Link: {url}\n\nExpires in 1 hour.',
    },
    'fr': {
        'tagline': 'Plateforme académique institutionnelle', 'hello': 'Bonjour',
        'footer': '© 2026 MINIMU · Système de gestion académique', 'team': "L'équipe MINIMU",
        'otp_subject': 'Votre code de vérification MINIMU',
        'otp_intro': "Nous avons reçu une demande d'accès à votre compte. Utilisez le code ci-dessous pour terminer votre connexion.",
        'otp_label': "Votre code d'accès", 'otp_valid': 'Valable', 'otp_minutes': '10 minutes',
        'otp_ignore': "Si vous n'avez pas demandé ce code, vous pouvez ignorer ce message.",
        'otp_warn': 'Ne partagez jamais ce code avec personne.',
        'otp_text': 'Votre code : {code}\n\nExpire dans 10 minutes.',
        'ac_subject': 'Activez votre compte MINIMU',
        'ac_intro': 'Votre compte MINIMU a été créé. Ce bouton vous permet de choisir votre mot de passe ; vous vous connectez avec cet e-mail.',
        'ac_button': 'ACTIVER MON COMPTE',
        'ac_expires': '3 jours',
        'ac_text': 'Lien : {url}\n\nExpire dans 3 jours.',
        'rs_subject': 'Réinitialisez votre mot de passe MINIMU',
        'rs_intro': 'Nous avons reçu une demande de réinitialisation du mot de passe de votre compte MINIMU. Cliquez sur le bouton pour créer un nouveau mot de passe.',
        'rs_button': 'RÉINITIALISER LE MOT DE PASSE', 'rs_copy': 'Ou copiez ce lien',
        'rs_expires': 'Ce lien expire dans', 'rs_hour': '1 heure',
        'rs_ignore': "Si vous n'avez pas demandé ce changement, vous pouvez ignorer cet e-mail. Votre compte reste sécurisé.",
        'rs_text': 'Lien : {url}\n\nExpire dans 1 heure.',
    },
    'pt': {
        'tagline': 'Plataforma Acadêmica Institucional', 'hello': 'Olá',
        'footer': '© 2026 MINIMU · Sistema de Gestão Acadêmica', 'team': 'Equipe MINIMU',
        'otp_subject': 'Seu código de verificação MINIMU',
        'otp_intro': 'Recebemos uma solicitação de acesso à sua conta. Use o código abaixo para concluir o login.',
        'otp_label': 'Seu código de acesso', 'otp_valid': 'Válido por', 'otp_minutes': '10 minutos',
        'otp_ignore': 'Se você não solicitou este código, pode ignorar esta mensagem.',
        'otp_warn': 'Nunca compartilhe este código com ninguém.',
        'otp_text': 'Seu código: {code}\n\nExpira em 10 minutos.',
        'ac_subject': 'Ative sua conta MINIMU',
        'ac_intro': 'Sua conta no MINIMU foi criada. Use este botão para escolher sua senha; você entra com este mesmo e-mail.',
        'ac_button': 'ATIVAR MINHA CONTA',
        'ac_expires': '3 dias',
        'ac_text': 'Link: {url}\n\nExpira em 3 dias.',
        'rs_subject': 'Redefina sua senha no MINIMU',
        'rs_intro': 'Recebemos uma solicitação para redefinir a senha da sua conta no MINIMU. Clique no botão para criar uma nova senha.',
        'rs_button': 'REDEFINIR SENHA', 'rs_copy': 'Ou copie este link',
        'rs_expires': 'Este link expira em', 'rs_hour': '1 hora',
        'rs_ignore': 'Se você não solicitou esta alteração, pode ignorar este e-mail. Sua conta continua segura.',
        'rs_text': 'Link: {url}\n\nExpira em 1 hora.',
    },
}


def normalize_language(lang):
    return lang if lang in SUPPORTED_LANGUAGES else DEFAULT_LANGUAGE


def _shell(t, lang, inner):
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f0f7eb;font-family:'Segoe UI',Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f0f7eb;padding:40px 20px;">
    <tr><td align="center">
      <table width="480" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:20px;overflow:hidden;box-shadow:0 4px 24px rgba(29,53,40,0.10);">
        <tr><td style="background:linear-gradient(135deg,#1d3528,#2a4a36);padding:36px 40px;text-align:center;">
          <div style="font-size:28px;font-weight:900;color:#ffffff;letter-spacing:3px;margin-bottom:4px;">MINIMU</div>
          <div style="font-size:11px;color:rgba(255,255,255,0.5);letter-spacing:2px;text-transform:uppercase;">{t['tagline']}</div>
        </td></tr>
        <tr><td style="padding:40px 40px 32px;">{inner}</td></tr>
        <tr><td style="background:#f7faf7;padding:20px 40px;border-top:1px solid #e5ede5;">
          <p style="margin:0;font-size:11px;color:#9aab9f;text-align:center;">{t['footer']}</p>
        </td></tr>
      </table>
    </td></tr>
  </table>
</body>
</html>"""


def _send(subject, text, html, email):
    msg = EmailMultiAlternatives(subject=subject, body=text, from_email=None, to=[email])
    msg.attach_alternative(html, 'text/html')
    msg.send(fail_silently=False)


def send_otp_email(email, code, name, lang=DEFAULT_LANGUAGE):
    lang = normalize_language(lang)
    t = _T[lang]
    inner = f"""
          <p style="margin:0 0 8px;font-size:15px;color:#6b8070;">{t['hello']}, <strong style="color:#1d3528;">{name}</strong></p>
          <p style="margin:0 0 32px;font-size:14px;color:#6b8070;line-height:1.6;">{t['otp_intro']}</p>
          <div style="background:#f0f7eb;border:2px dashed #C9A84C;border-radius:14px;padding:28px;text-align:center;margin-bottom:32px;">
            <div style="font-size:11px;font-weight:700;color:#6b8070;letter-spacing:2px;text-transform:uppercase;margin-bottom:12px;">{t['otp_label']}</div>
            <div style="font-size:42px;font-weight:900;color:#1d3528;letter-spacing:12px;font-family:'Courier New',monospace;">{code}</div>
            <div style="font-size:11px;color:#9aab9f;margin-top:12px;">{t['otp_valid']} <strong style="color:#C9A84C;">{t['otp_minutes']}</strong></div>
          </div>
          <p style="margin:0 0 12px;font-size:12px;color:#9aab9f;line-height:1.6;">{t['otp_ignore']}</p>
          <p style="margin:0;font-size:12px;color:#ef4444;font-weight:600;">{t['otp_warn']}</p>"""
    text = f"{t['hello']} {name},\n\n{t['otp_text'].format(code=code)}\n\n— {t['team']}"
    _send(t['otp_subject'], text, _shell(t, lang, inner), email)


def _send_link(kind, valid, email, name, reset_url, lang):
    lang = normalize_language(lang)
    t = _T[lang]
    inner = f"""
          <p style="margin:0 0 8px;font-size:15px;color:#6b8070;">{t['hello']}, <strong style="color:#1d3528;">{name}</strong></p>
          <p style="margin:0 0 32px;font-size:14px;color:#6b8070;line-height:1.6;">{t[f'{kind}_intro']}</p>
          <div style="text-align:center;margin-bottom:32px;">
            <a href="{reset_url}" style="display:inline-block;padding:16px 40px;background:linear-gradient(135deg,#2E5E1E,#3d7a25);color:#ffffff;font-size:14px;font-weight:700;text-decoration:none;border-radius:30px;box-shadow:0 6px 20px rgba(46,94,30,0.30);letter-spacing:1px;">{t[f'{kind}_button']}</a>
          </div>
          <div style="background:#f0f7eb;border:2px dashed #C9A84C;border-radius:14px;padding:16px 20px;margin-bottom:24px;">
            <div style="font-size:10px;font-weight:700;color:#6b8070;letter-spacing:2px;text-transform:uppercase;margin-bottom:6px;">{t['rs_copy']}</div>
            <div style="font-size:11px;color:#1d3528;word-break:break-all;font-family:'Courier New',monospace;">{reset_url}</div>
          </div>
          <p style="margin:0 0 8px;font-size:12px;color:#9aab9f;line-height:1.6;">{t['rs_expires']} <strong style="color:#C9A84C;">{t[valid]}</strong>.</p>
          <p style="margin:0;font-size:12px;color:#9aab9f;line-height:1.6;">{t['rs_ignore']}</p>"""
    text = f"{t['hello']} {name},\n\n{t[f'{kind}_text'].format(url=reset_url)}\n\n— {t['team']}"
    _send(t[f'{kind}_subject'], text, _shell(t, lang, inner), email)


def send_reset_email(email, name, reset_url, lang=DEFAULT_LANGUAGE):
    _send_link('rs', 'rs_hour', email, name, reset_url, lang)


def send_activation_email(email, name, url, lang=DEFAULT_LANGUAGE):
    """Primer acceso: la persona elige su contraseña; nadie más llega a conocerla."""
    _send_link('ac', 'ac_expires', email, name, url, lang)
