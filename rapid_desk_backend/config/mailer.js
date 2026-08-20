const nodemailer = require('nodemailer');
const path = require('path');
require('dotenv').config();

const transporter = nodemailer.createTransport({
  host: 'smtp.gmail.com',
  port: 465,
  secure: true,
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS
  },
  tls: {
    rejectUnauthorized: false
  }
});

/**
 * Send Professional Branded Email using Local Assets
 */
const sendEmail = async (to, subject, otp, userName = "User") => {
  try {
    const mailOptions = {
      from: `"Rapid Desk Support" <${process.env.EMAIL_USER}>`,
      to: to,
      subject: subject,
      html: `
        <!DOCTYPE html>
        <html lang="en">
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
            * { box-sizing: border-box; margin: 0; padding: 0; }

            body {
              background-color: #F8FAFC;
              font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
              -webkit-font-smoothing: antialiased;
            }

            .wrapper {
              background-color: #F8FAFC;
              padding: 40px 16px;
              width: 100%;
            }

            .container {
              max-width: 560px;
              margin: 0 auto;
              background-color: #ffffff;
              border-radius: 20px;
              overflow: hidden;
              border: 1px solid #E2E8F0;
            }

            /* ── Header ── */
            .header {
              background-color: #ffffff;
              padding: 32px 40px 28px;
              text-align: center;
              border-bottom: 1px solid #E2E8F0;
            }

            .header img {
              height: 64px;
              display: block;
              margin: 0 auto;
            }

            /* ── Body ── */
            .body {
              padding: 40px 40px 32px;
              text-align: center;
            }

            .icon-wrap {
              width: 64px;
              height: 64px;
              background-color: #EFF6FF;
              border-radius: 18px;
              display: flex;
              align-items: center;
              justify-content: center;
              margin: 0 auto 24px;
            }

            .eyebrow {
              font-size: 11px;
              font-weight: 700;
              letter-spacing: 2px;
              color: #2563EB;
              text-transform: uppercase;
              margin-bottom: 12px;
            }

            .greeting {
              font-size: 22px;
              font-weight: 700;
              color: #0F172A;
              letter-spacing: -0.4px;
              margin-bottom: 12px;
            }

            .description {
              font-size: 15px;
              line-height: 1.65;
              color: #64748B;
              margin-bottom: 32px;
            }

            /* ── OTP Block ── */
            .otp-container {
              background-color: #F8FAFC;
              border: 1.5px solid #E2E8F0;
              border-radius: 16px;
              padding: 28px 24px;
              margin-bottom: 28px;
            }

            .otp-label {
              font-size: 11px;
              font-weight: 600;
              letter-spacing: 1.5px;
              color: #94A3B8;
              text-transform: uppercase;
              margin-bottom: 14px;
            }

            .otp-code {
              font-size: 42px;
              font-weight: 700;
              color: #0F172A;
              letter-spacing: 14px;
              font-variant-numeric: tabular-nums;
              line-height: 1;
            }

            .otp-divider {
              width: 40px;
              height: 3px;
              background-color: #2563EB;
              border-radius: 2px;
              margin: 16px auto 0;
            }

            /* ── Timer note ── */
            .timer-note {
              background-color: #EFF6FF;
              border: 1px solid #BFDBFE;
              border-radius: 12px;
              padding: 14px 18px;
              margin-bottom: 28px;
              text-align: left;
              display: flex;
              gap: 10px;
              align-items: flex-start;
            }

            .timer-note-dot {
              width: 6px;
              height: 6px;
              background-color: #2563EB;
              border-radius: 50%;
              flex-shrink: 0;
              margin-top: 6px;
            }

            .timer-note p {
              font-size: 13px;
              color: #2563EB;
              line-height: 1.55;
            }

            .timer-note strong {
              font-weight: 600;
            }

            /* ── Ignore note ── */
            .ignore-note {
              font-size: 13px;
              color: #94A3B8;
              line-height: 1.6;
            }

            /* ── Footer ── */
            .footer {
              background-color: #F8FAFC;
              border-top: 1px solid #E2E8F0;
              padding: 24px 40px;
              text-align: center;
            }

            .powered-label {
              font-size: 10px;
              font-weight: 600;
              letter-spacing: 1.5px;
              color: #CBD5E1;
              text-transform: uppercase;
              margin-bottom: 10px;
            }

            .footer img {
              height: 22px;
              opacity: 0.55;
              display: block;
              margin: 0 auto 16px;
            }

            .copyright {
              font-size: 12px;
              color: #CBD5E1;
            }
          </style>
        </head>
        <body>
          <div class="wrapper">
            <div class="container">

              <!-- Header -->
              <div class="header">
                <img src="cid:rapid_logo" alt="Rapid Desk">
              </div>

              <!-- Body -->
              <div class="body">

                <p class="eyebrow">Email Verification</p>
                <h1 class="greeting">Hello, ${userName}</h1>
                <p class="description">
                  Welcome to <strong style="color:#0F172A;">Rapid Desk</strong>. Use the verification code below to complete your sign-in. Do not share this code with anyone.
                </p>

                <!-- OTP Block -->
                <div class="otp-container">
                  <p class="otp-label">Your verification code</p>
                  <p class="otp-code">${otp}</p>
                  <div class="otp-divider"></div>
                </div>

                <!-- Timer note -->
                <table width="100%" cellspacing="0" cellpadding="0" style="margin-bottom:24px;">
                  <tr>
                    <td style="background-color:#EFF6FF; border:1px solid #BFDBFE; border-radius:12px; padding:14px 18px;">
                      <table cellspacing="0" cellpadding="0">
                        <tr>
                          <td style="vertical-align:top; padding-top:4px; padding-right:10px;">
                            <div style="width:6px;height:6px;background:#2563EB;border-radius:50%;"></div>
                          </td>
                          <td>
                            <p style="font-size:13px;color:#2563EB;line-height:1.55;margin:0;">
                              This code expires in <strong>5 minutes</strong>. Request a new one if it expires.
                            </p>
                          </td>
                        </tr>
                      </table>
                    </td>
                  </tr>
                </table>

                <p class="ignore-note">
                  If you did not request this verification, you can safely ignore this email. Your account remains secure.
                </p>

              </div>

              <!-- Footer -->
              <div class="footer">
                <p class="powered-label">Powered by</p>
                <a href="https://digiinksolutions.com/" target="_blank">
                  <img src="cid:digiink_logo" alt="Digiink Solutions LLP">
                </a>
                <p class="copyright">© 2026 Rapid Desk. All rights reserved.</p>
              </div>

            </div>
          </div>
        </body>
        </html>
      `,
      attachments: [
        {
          filename: 'rapid_logo.png',
          path: path.join(__dirname, '../assets/images/rapid_logo.png'),
          cid: 'rapid_logo'
        },
        {
          filename: 'digiink_logo.png',
          path: path.join(__dirname, '../assets/images/digiink_logo.png'),
          cid: 'digiink_logo'
        }
      ]
    };

    await transporter.sendMail(mailOptions);
    return true;
  } catch (error) {
    console.error("Email Sending Error:", error);
    return false;
  }
};

module.exports = sendEmail;