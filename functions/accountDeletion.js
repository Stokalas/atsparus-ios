const { getAuth } = require("firebase-admin/auth");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const { logger } = require("firebase-functions");
const { onCall, HttpsError } = require("firebase-functions/v2/https");

const lockDurationMs = 2 * 60 * 60 * 1000;

async function deleteUsage(db, uid) {
  const days = await db.collection("storyGenerationUsage").listDocuments();
  for (let offset = 0; offset < days.length; offset += 400) {
    const batch = db.batch();
    for (const day of days.slice(offset, offset + 400)) {
      batch.delete(day.collection("users").doc(uid));
    }
    await batch.commit();
  }
}

exports.deleteAccount = onCall({
  region: "europe-west1",
  timeoutSeconds: 120,
  maxInstances: 2,
}, async (request) => {
  if (!request.auth || request.auth.token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError("unauthenticated", "Sign in to delete your account.");
  }

  const { uid } = request.auth;

  const auth = getAuth();
  try {
    // Callable authentication verifies the signature. Also reject a revoked session.
    const bearerToken = request.rawRequest.get("authorization")?.split(" ")[1];
    if (!bearerToken || (await auth.verifyIdToken(bearerToken, true)).uid !== uid) {
      throw new HttpsError("unauthenticated", "Sign in to delete your account.");
    }
  } catch (error) {
    // A repeated request can clean up remaining data for an already removed account.
    if (error.code !== "auth/user-not-found") {
      const authError = new Set(["auth/id-token-revoked", "auth/id-token-expired", "auth/user-disabled"]);
      if (error instanceof HttpsError) throw error;
      if (authError.has(error.code)) {
        throw new HttpsError("unauthenticated", "A valid session is required to delete your account.");
      }
      logger.warn("Account deletion authentication could not be verified", { code: error.code });
      throw new HttpsError("unavailable", "Account deletion could not be started.");
    }
  }

  try {
    const db = getFirestore();
    // Hold the write block past the expiry of any previously issued ID token.
    await db.collection("accountDeletionLocks").doc(uid).set({
      expiresAt: Timestamp.fromMillis(Date.now() + lockDurationMs),
    });
    await db.recursiveDelete(db.collection("users").doc(uid));
    await deleteUsage(db, uid);
    try {
      await auth.deleteUser(uid);
    } catch (error) {
      if (error.code !== "auth/user-not-found") throw error;
    }
    return { deleted: true };
  } catch (error) {
    logger.error("Account deletion could not be completed", { code: error.code });
    throw new HttpsError("unavailable", "Account deletion could not be completed. Try again.");
  }
});
