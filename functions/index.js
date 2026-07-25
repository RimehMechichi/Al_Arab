const crypto = require("node:crypto");

const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore, Timestamp} = require("firebase-admin/firestore");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");

initializeApp();

const REGION = "us-central1";
const MAIL_COLLECTION = "mail";
const RATE_LIMIT_COLLECTION = "emailSignInRateLimits";
const RATE_LIMIT_MS = 60 * 1000;
const CONTINUE_URL =
  "https://al-arab-21a55.firebaseapp.com/email-sign-in";

const actionCodeSettings = {
  url: CONTINUE_URL,
  handleCodeInApp: true,
  iOS: {bundleId: "com.alarab.news"},
  android: {
    packageName: "com.alarab.news",
    installApp: false,
  },
};

function normalizeEmail(value) {
  if (typeof value !== "string") return null;
  const email = value.trim().toLowerCase();
  if (email.length > 254) return null;
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ? email : null;
}

function escapeHtml(value) {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}

exports.requestEmailSignIn = onCall(
  {
    region: REGION,
    timeoutSeconds: 30,
    memory: "256MiB",
  },
  async (request) => {
    const email = normalizeEmail(request.data?.email);
    if (!email) {
      throw new HttpsError(
        "invalid-argument",
        "A valid email address is required.",
      );
    }

    try {
      const link = await getAuth().generateSignInWithEmailLink(
        email,
        actionCodeSettings,
      );
      const firestore = getFirestore();
      const emailHash = crypto.createHash("sha256").update(email).digest("hex");
      const rateLimitRef = firestore
        .collection(RATE_LIMIT_COLLECTION)
        .doc(emailHash);
      const mailRef = firestore.collection(MAIL_COLLECTION).doc();
      const now = Timestamp.now();

      await firestore.runTransaction(async (transaction) => {
        const previous = await transaction.get(rateLimitRef);
        const lastRequestedAt = previous.get("lastRequestedAt");
        if (
          lastRequestedAt instanceof Timestamp &&
          now.toMillis() - lastRequestedAt.toMillis() < RATE_LIMIT_MS
        ) {
          throw new HttpsError(
            "resource-exhausted",
            "Please wait before requesting another sign-in link.",
          );
        }

        transaction.set(rateLimitRef, {lastRequestedAt: now});
        transaction.set(mailRef, {
          to: [email],
          message: {
            subject: "رابط تسجيل الدخول إلى العرب",
            text:
              "افتح الرابط التالي لتسجيل الدخول إلى تطبيق العرب:\n\n" +
              link,
            html:
              '<div dir="rtl" style="font-family:Arial,sans-serif">' +
              "<h2>تسجيل الدخول إلى العرب</h2>" +
              "<p>اضغط على الزر التالي لإكمال تسجيل الدخول:</p>" +
              '<p><a href="' +
              escapeHtml(link) +
              '" style="background:#9C1B20;color:#fff;padding:12px 20px;' +
              'text-decoration:none;border-radius:6px">تسجيل الدخول</a></p>' +
              "<p>إذا لم تطلب هذا الرابط، تجاهل هذه الرسالة.</p>" +
              "</div>",
          },
        });
      });

      logger.info("Queued passwordless sign-in email", {
        mailDocumentId: mailRef.id,
      });
      return {queued: true};
    } catch (error) {
      if (error instanceof HttpsError) throw error;
      logger.error("Could not queue passwordless sign-in email", error);
      throw new HttpsError(
        "internal",
        "The sign-in email could not be queued.",
      );
    }
  },
);
