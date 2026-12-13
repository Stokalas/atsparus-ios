const { cloudScenarios } = require("./cloudScenarios");

const scenarios = new Map([
  ["parcelFee", {
    firstKey: "message",
    placeholders: ["[PARCEL]", "[FEE]", "[LINK]"],
    brief: "An imaginary parcel notice describes an unexpected delivery fee. The follow-up refers to the same parcel, fee, and simulated link placeholder. Preserve the lesson's warning signs without adding pressure tactics, real contact details, or payment instructions.",
  }],
  ["acquaintanceTransfer", {
    firstKey: "message",
    placeholders: ["[NAME]", "[AMOUNT]"],
    brief: "A fictional message from an unfamiliar number claims to be from [NAME] and mentions a short-term loan of [AMOUNT]. The follow-up refers to the same name and amount. Preserve the ambiguity about the sender's identity and omit account details or transfer instructions.",
  }],
  ["jobDeposit", {
    firstKey: "email",
    placeholders: ["[ROLE]", "[FEE]", "[LINK]"],
    brief: "An imaginary recruitment email describes a remote [ROLE] position and mentions an unexpected equipment deposit before signing. The follow-up mentions a draft agreement and the same fee and simulated link placeholder. Omit real companies and instructions for making a payment.",
  }],
  ["accountNotice", {
    firstKey: "email",
    placeholders: ["[SERVICE]", "[DEVICE]"],
    brief: "A legitimate routine notice describes a sign-in to [SERVICE] from [DEVICE]. The follow-up is an automatic reply that repeats the sign-in information. Use a neutral tone. Neither message requests action or contains urgency, a link, or a request for data.",
    forbiddenFragments: ["slaptažod", "kortel", "kodą", "nuorod", "sumok", "skub", "garantuot"],
  }],
]);

function scenarioFor(data) {
  if (!data || typeof data !== "object" || typeof data.pattern !== "string") {
    return undefined;
  }
  const scenario = scenarios.get(data.pattern);
  if (Object.keys(data).length === 1) return scenario;

  const cloud = cloudScenarios.get(data.pattern);
  if (!scenario || !cloud || Object.keys(data).length !== 2 ||
      typeof data.variant !== "string" || !Object.hasOwn(cloud.variantContext, data.variant)) {
    return undefined;
  }
  return {
    ...scenario,
    brief: cloud.initial,
    context: cloud.variantContext[data.variant],
    followUp: cloud.followUp,
  };
}

function requestBody(scenario) {
  const varied = scenario.context !== undefined;
  const properties = {
    [scenario.firstKey]: { type: "string" },
    "follow-up": { type: "string" },
  };
  if (varied) properties.scene = { type: "string" };

  return {
    model: "gpt-6-luna",
    store: false,
    reasoning: { effort: "none" },
    max_output_tokens: varied ? 500 : 400,
    instructions: varied ? [
      "Write a short simulated exercise in natural Lithuanian for a fraud-awareness app.",
      "The scene field is one short sentence in the second person about an ordinary moment or motivation. Continue from the stated context without spoiling the result of any verification.",
      "Keep the messages concise. Let the first read naturally for its channel and let the follow-up answer the learner's question instead of copying the first.",
      "You can vary tone, rhythm, and small everyday details. Keep the core event and amount consistent. The initial message must include each supplied placeholder once, literally unchanged. The follow-up can reuse any relevant placeholders or omit them.",
      "Use no real people or companies, domains, URLs, addresses, contact details, digit strings, account details, payment instructions, or Markdown. Use only the supplied placeholders for fictional identifiers.",
      "Write the scene and the two messages. Do not include choices, advice, a verdict, or a debrief.",
    ].join(" ") : [
      "Write two fictional incoming messages for a Lithuanian fraud-awareness exercise.",
      "Use natural Lithuanian, roughly 25–40 words in each message.",
      "Use only the scenario facts and repeat every required placeholder once in each message.",
      "Do not include real names, domains, URLs, email addresses, numbers, account details, or instructions for making a payment.",
      "Leave placeholders literally unchanged. Do not include choices, advice, explanations, or Markdown.",
    ].join(" "),
    input: [
      scenario.brief,
      ...(varied ? [
        "Opening context: " + scenario.context,
        "Write the scene as a separate field. Its details should fit the initial message and the follow-up.",
        "Follow-up: " + scenario.followUp,
      ] : ["Start with the initial message and follow with a short follow-up."]),
      "Required placeholders: " + scenario.placeholders.join(", "),
    ].join("\n"),
    text: {
      format: {
        type: "json_schema",
        name: "atsparus_scenario",
        strict: true,
        schema: {
          type: "object",
          properties,
          required: Object.keys(properties),
          additionalProperties: false,
        },
      },
    },
  };
}

function responseText(response, scenario) {
  if (response.status !== "completed" || !Array.isArray(response.output)) {
    throw new Error("Incomplete model response");
  }

  const content = response.output
    .filter((item) => item.type === "message")
    .flatMap((item) => item.content);
  if (content.length !== 1 || content[0]?.type !== "output_text" ||
      typeof content[0].text !== "string" || content[0].text.length > 5000) {
    throw new Error("Missing model text");
  }

  const messages = JSON.parse(content[0].text);
  const varied = scenario.context !== undefined;
  const keys = [scenario.firstKey, "follow-up"];
  if (varied) keys.push("scene");
  if (!messages || typeof messages !== "object" || Object.keys(messages).length !== keys.length) {
    throw new Error("Unexpected message keys");
  }

  for (const key of keys) {
    const message = messages[key];
    const minLength = varied && key !== scenario.firstKey ? 12 : 40;
    const maxLength = key === "scene" ? 220 : 650;
    if (typeof message !== "string" || message.trim().length < minLength || message.length > maxLength) {
      throw new Error("Invalid message length");
    }
    const tokens = message.match(/\[[^\]]*\]/g) ?? [];
    const allowedTokens = key === "scene" ? [] : scenario.placeholders;
    const requiresEveryToken = !varied || key === scenario.firstKey;
    if (!tokens.every((token) => allowedTokens.includes(token)) ||
        new Set(tokens).size !== tokens.length ||
        (requiresEveryToken && tokens.length !== allowedTokens.length)) {
      throw new Error("Unexpected placeholders");
    }
    const plainText = message.replace(/\[[^\]]*\]/g, "");
    if (/@|https?:|www\.|[\[\]<>]|\p{N}|[\p{L}\p{N}-]+\.[\p{L}]{2,}/iu.test(plainText) ||
        scenario.forbiddenFragments?.some((fragment) => plainText.toLowerCase().includes(fragment))) {
      throw new Error("Unexpected message content");
    }
  }

  return JSON.stringify(messages);
}

module.exports = { scenarioFor, requestBody, responseText };
