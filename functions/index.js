// ════════════════════════════════════════════════════════════════════════════
// 📦  functions/index.js
//
//  Firebase Cloud Functions — Node.js 18
//
//  Triggers:
//   1. onMailQueued   → watches 'mail_queue' collection
//                       → sends FCM push notification via Admin SDK
//                       → sends email via Nodemailer + Gmail OAuth2
//                         (swap for SendGrid if you prefer)
//
//  Setup:
//   cd functions
//   npm install firebase-admin firebase-functions nodemailer
//   firebase deploy --only functions
//
//  Required env config (set via Firebase CLI or .env):
//   EMAIL_USER     → your Gmail address (e.g. medimeet.app@gmail.com)
//   EMAIL_PASSWORD → Gmail App Password (NOT your account password)
//                    Generate at: Google Account → Security → App Passwords
// ════════════════════════════════════════════════════════════════════════════

const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { setGlobalOptions }  = require('firebase-functions/v2');
const admin                  = require('firebase-admin');
const nodemailer             = require('nodemailer');

admin.initializeApp();

// ── Set region close to your users ───────────────────────────────────────────
setGlobalOptions({ region: 'asia-south1' });   // Mumbai — change as needed

// ── Nodemailer transporter (Gmail App Password) ───────────────────────────────
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASSWORD,   // Gmail App Password
  },
});

// ════════════════════════════════════════════════════════════════════════════
//  MAIN TRIGGER — fires when a doc is added to 'mail_queue'
// ════════════════════════════════════════════════════════════════════════════

exports.onMailQueued = onDocumentCreated('mail_queue/{docId}', async (event) => {
  const snap     = event.data;
  const data     = snap.data();
  const docRef   = snap.ref;

  const {
    to,
    subject,
    template,
    data: templateData = {},
    fcmToken,
  } = data;

  const results = { push: 'skipped', email: 'skipped' };

  // ── 1. Send FCM push notification ──────────────────────────────────────────
  if (fcmToken) {
    try {
      const isApproval = template === 'approval';
      const message    = {
        token      : fcmToken,
        notification: {
          title: isApproval
            ? '🎉 Application Approved!'
            : '❌ Application Not Approved',
          body: isApproval
            ? `Congratulations ${templateData.name || ''}! Your ${templateData.role || ''} account is approved. Log in now.`
            : `Your ${templateData.role || ''} application was not approved. ${templateData.reason ? 'Reason: ' + templateData.reason : 'Contact support for details.'}`,
        },
        android: {
          notification: {
            channelId   : 'medimeet_main',
            priority    : 'high',
            clickAction : 'FLUTTER_NOTIFICATION_CLICK',
          },
        },
        apns: {
          payload: {
            aps: { sound: 'default', badge: 1 },
          },
        },
        data: {
          type    : template,
          role    : templateData.role || '',
          click_action: 'FLUTTER_NOTIFICATION_CLICK',
        },
      };

      await admin.messaging().send(message);
      results.push = 'sent';
      console.log(`✅ Push sent to ${to}`);
    } catch (err) {
      console.error('❌ Push error:', err.message);
      results.push = `error: ${err.message}`;
    }
  }

  // ── 2. Send email ───────────────────────────────────────────────────────────
  if (to) {
    try {
      const html = template === 'approval'
        ? buildApprovalEmail(templateData)
        : buildRejectionEmail(templateData);

      await transporter.sendMail({
        from   : `"MediMeet" <${process.env.EMAIL_USER}>`,
        to,
        subject,
        html,
      });

      results.email = 'sent';
      console.log(`✅ Email sent to ${to}`);
    } catch (err) {
      console.error('❌ Email error:', err.message);
      results.email = `error: ${err.message}`;
    }
  }

  // ── 3. Update mail_queue doc with result ────────────────────────────────────
  await docRef.update({
    status     : 'processed',
    results,
    processedAt: admin.firestore.FieldValue.serverTimestamp(),
  });
});

// ════════════════════════════════════════════════════════════════════════════
//  EMAIL TEMPLATES  (inline HTML — no extra deps needed)
// ════════════════════════════════════════════════════════════════════════════

function buildApprovalEmail({ name = 'User', role = 'Professional', email = '', loginUrl = 'https://medimeet.app/login' }) {
  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Application Approved</title>
</head>
<body style="margin:0;padding:0;background:#f1f5f9;font-family:Arial,Helvetica,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f1f5f9;padding:40px 0;">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0"
               style="background:#ffffff;border-radius:16px;overflow:hidden;box-shadow:0 4px 24px rgba(0,0,0,0.08);">

          <!-- Header -->
          <tr>
            <td style="background:linear-gradient(135deg,#0EA5A0 0%,#0d8c87 100%);padding:40px 40px 32px;text-align:center;">
              <div style="width:64px;height:64px;background:rgba(255,255,255,0.2);border-radius:50%;margin:0 auto 16px;display:flex;align-items:center;justify-content:center;">
                <span style="font-size:32px;">✅</span>
              </div>
              <h1 style="color:#ffffff;margin:0;font-size:26px;font-weight:700;">Application Approved!</h1>
              <p style="color:rgba(255,255,255,0.85);margin:8px 0 0;font-size:15px;">Welcome to the MediMeet family</p>
            </td>
          </tr>

          <!-- Body -->
          <tr>
            <td style="padding:40px;">
              <p style="color:#374151;font-size:16px;margin:0 0 16px;">Dear <strong>${name}</strong>,</p>
              <p style="color:#374151;font-size:15px;line-height:1.7;margin:0 0 24px;">
                We are thrilled to inform you that your MediMeet <strong>${role}</strong> application has been
                reviewed and <strong style="color:#0EA5A0;">approved</strong>! 🎉
              </p>
              <p style="color:#374151;font-size:15px;line-height:1.7;margin:0 0 32px;">
                You can now log in to the MediMeet app using your registered credentials and start
                managing your schedule, appointments, and patient interactions right away.
              </p>

              <!-- Credentials box -->
              <table width="100%" cellpadding="0" cellspacing="0"
                     style="background:#f0fdfc;border:1px solid #99f6e4;border-radius:12px;margin-bottom:32px;">
                <tr>
                  <td style="padding:24px;">
                    <p style="margin:0 0 8px;font-size:13px;font-weight:700;color:#0EA5A0;letter-spacing:1px;text-transform:uppercase;">Your Login Details</p>
                    <p style="margin:0 0 6px;color:#374151;font-size:14px;">
                      📧 <strong>Email:</strong> ${email}
                    </p>
                    <p style="margin:0;color:#374151;font-size:14px;">
                      🔑 <strong>Password:</strong> The password you set during registration
                    </p>
                  </td>
                </tr>
              </table>

              <!-- CTA button -->
              <div style="text-align:center;margin-bottom:32px;">
                <a href="${loginUrl}"
                   style="display:inline-block;background:linear-gradient(135deg,#0EA5A0,#0d8c87);color:#ffffff;
                          text-decoration:none;padding:14px 40px;border-radius:10px;
                          font-size:15px;font-weight:700;letter-spacing:0.5px;">
                  Log In to MediMeet →
                </a>
              </div>

              <p style="color:#6b7280;font-size:13px;line-height:1.6;margin:0;">
                If you have any questions, please contact our support team at
                <a href="mailto:support@medimeet.app" style="color:#0EA5A0;">support@medimeet.app</a>.
              </p>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td style="background:#f9fafb;padding:24px 40px;border-top:1px solid #e5e7eb;text-align:center;">
              <p style="color:#9ca3af;font-size:12px;margin:0;">
                © 2025 MediMeet. All rights reserved.<br/>
                This email was sent because you registered as a ${role} on MediMeet.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
}

function buildRejectionEmail({ name = 'User', role = 'Professional', reason = '' }) {
  const reasonHtml = reason
    ? `<table width="100%" cellpadding="0" cellspacing="0"
             style="background:#fff7ed;border:1px solid #fed7aa;border-radius:12px;margin-bottom:28px;">
         <tr>
           <td style="padding:20px;">
             <p style="margin:0 0 6px;font-size:13px;font-weight:700;color:#c2410c;letter-spacing:1px;text-transform:uppercase;">Reason Provided</p>
             <p style="margin:0;color:#374151;font-size:14px;line-height:1.6;">${reason}</p>
           </td>
         </tr>
       </table>`
    : '';

  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Application Status Update</title>
</head>
<body style="margin:0;padding:0;background:#f1f5f9;font-family:Arial,Helvetica,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f1f5f9;padding:40px 0;">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0"
               style="background:#ffffff;border-radius:16px;overflow:hidden;box-shadow:0 4px 24px rgba(0,0,0,0.08);">

          <!-- Header -->
          <tr>
            <td style="background:linear-gradient(135deg,#ef4444 0%,#dc2626 100%);padding:40px 40px 32px;text-align:center;">
              <div style="font-size:40px;margin-bottom:12px;">📋</div>
              <h1 style="color:#ffffff;margin:0;font-size:24px;font-weight:700;">Application Status Update</h1>
              <p style="color:rgba(255,255,255,0.85);margin:8px 0 0;font-size:14px;">MediMeet ${role} Registration</p>
            </td>
          </tr>

          <!-- Body -->
          <tr>
            <td style="padding:40px;">
              <p style="color:#374151;font-size:16px;margin:0 0 16px;">Dear <strong>${name}</strong>,</p>
              <p style="color:#374151;font-size:15px;line-height:1.7;margin:0 0 24px;">
                Thank you for applying to join MediMeet as a <strong>${role}</strong>. After reviewing your
                application, we regret to inform you that we are unable to approve your registration at this time.
              </p>

              ${reasonHtml}

              <p style="color:#374151;font-size:15px;line-height:1.7;margin:0 0 28px;">
                You are welcome to re-apply after addressing the above or contact our support team
                for clarification. We appreciate your interest in MediMeet.
              </p>

              <!-- Support button -->
              <div style="text-align:center;margin-bottom:32px;">
                <a href="mailto:support@medimeet.app"
                   style="display:inline-block;background:#374151;color:#ffffff;
                          text-decoration:none;padding:13px 36px;border-radius:10px;
                          font-size:14px;font-weight:600;">
                  Contact Support
                </a>
              </div>

              <p style="color:#6b7280;font-size:13px;line-height:1.6;margin:0;">
                If you believe this decision was made in error, please reach out to
                <a href="mailto:support@medimeet.app" style="color:#0EA5A0;">support@medimeet.app</a>
                with your application details.
              </p>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td style="background:#f9fafb;padding:24px 40px;border-top:1px solid #e5e7eb;text-align:center;">
              <p style="color:#9ca3af;font-size:12px;margin:0;">
                © 2025 MediMeet. All rights reserved.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
}