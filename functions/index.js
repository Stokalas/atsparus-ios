const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { logger } = require("firebase-functions");
const { defineSecret } = require("firebase-functions/params");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { scenarioFor, requestBody, responseText } = require("./storyVariants");

initializeApp();

exports.deleteAccount = require("./accountDeletion").deleteAccount;

const openAIKey = defineSecret("OPENAI_API_KEY");
const perUserDailyLimit = 15;
const projectDailyLimit = 60;

// Reserve usage before contacting OpenAI. A failed upstream request may still be billed.
async function reserveGeneration(uid) {
  const db = getFirestore();
  const day = new Date().toISOString().slice(0, 10);
  const project = db.collection("storyGenerationUsage").doc(day);
  const user = project.collection("users").doc(uid);
  const deletionLock = db.collection("accountDeletionLocks").doc(uid);

  await db.runTransaction(async (transaction) => {
    const [projectDoc, userDoc, lock] = await transaction.getAll(project, user, deletionLock);
    if (lock.data()?.expiresAt?.toMillis() > Date.now()) {
      throw new HttpsError("failed-precondition", "Account deletion is in progress.");
    }
    const projectCount = projectDoc.data()?.count ?? 0;
    const userCount = userDoc.data()?.count ?? 0;
    if (projectCount >= projectDailyLimit || userCount >= perUserDailyLimit) {
      throw new HttpsError("resource-exhausted", "Daily generation limit reached.");
    }
    transaction.set(project, { count: projectCount + 1 });
    transaction.set(user, { count: userCount + 1 });
  });
}

exports.generatePracticeStory = onCall({
  region: "europe-west1",
  secrets: [openAIKey],
  timeoutSeconds: 25,
  maxInstances: 2,
}, async (request) => {
  if (!request.auth || request.auth.token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError("unauthenticated", "Sign in to use cloud generation.");
  }

  const scenario = scenarioFor(request.data);
  if (!scenario) {
    throw new HttpsError("invalid-argument", "Unknown practice scenario.");
  }

  await reserveGeneration(request.auth.uid);

  try {
    const upstream = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: {
        Authorization: "Bearer " + openAIKey.value(),
        "Content-Type": "application/json",
      },
      body: JSON.stringify(requestBody(scenario)),
      signal: AbortSignal.timeout(14_000),
    });
    if (!upstream.ok) {
      logger.warn("OpenAI story request failed", { status: upstream.status });
      throw new HttpsError("unavailable", "Cloud generation is temporarily unavailable.");
    }

    return { text: responseText(await upstream.json(), scenario) };
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    logger.warn("Cloud story generation did not complete", { reason: error.name });
    throw new HttpsError("unavailable", "Cloud generation is temporarily unavailable.");
  }
});
