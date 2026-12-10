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
  if (!data || typeof data !== "object" || Object.keys(data).length !== 1 ||
      typeof data.pattern !== "string") {
    return undefined;
  }
  return scenarios.get(data.pattern);
}

function requestBody(scenario) {
  return {
    model: "gpt-6-luna",
    store: false,
    reasoning: { effort: "none" },
    max_output_tokens: 400,
    instructions: [
      "Write two fictional incoming messages for a Lithuanian fraud-awareness exercise.",
      "Use natural Lithuanian, roughly 25–40 words in each message.",
      "Use only the scenario facts and repeat every required placeholder once in each message.",
      "Do not include real names, domains, URLs, email addresses, numbers, account details, or instructions for making a payment.",
      "Leave placeholders literally unchanged. Do not include choices, advice, explanations, or Markdown.",
    ].join(" "),
    input: [
      scenario.brief,
      "Start with the initial message and follow with a short follow-up.",
      "Required placeholders: " + scenario.placeholders.join(", "),
    ].join("\n"),
    text: {
      format: {
        type: "json_schema",
        name: "atsparus_scenario",
        strict: true,
        schema: {
          type: "object",
          properties: {
            [scenario.firstKey]: { type: "string" },
            "follow-up": { type: "string" },
          },
          required: [scenario.firstKey, "follow-up"],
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
  if (!messages || typeof messages !== "object" || Object.keys(messages).length !== 2) {
    throw new Error("Unexpected message keys");
  }

  for (const key of [scenario.firstKey, "follow-up"]) {
    const message = messages[key];
    if (typeof message !== "string" || message.length < 40 || message.length > 650) {
      throw new Error("Invalid message length");
    }
    const tokens = message.match(/\[[^\]]*\]/g) ?? [];
    if (tokens.length !== scenario.placeholders.length ||
        !scenario.placeholders.every((token) => tokens.includes(token))) {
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
