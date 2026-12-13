// Selectable only by ID. The app supplies the matching independent verification result.
const cloudScenarios = new Map([
  ["parcelFee", {
    initial: "The first SMS describes a supposed delivery problem and an unexpected fee. Use the parcel reference, fee, and simulated link placeholders to make the claim clear.",
    variantContext: {
      inTransit: "The recipient is waiting for a parcel still in transit. Add a neutral detail about the wait.",
      pickupReady: "The recipient was expecting to collect a parcel from a locker. Add a neutral detail about their plans.",
      unknownReference: "The recipient has the original order confirmation to compare with the text. Add a neutral detail about the order.",
    },
    followUp: "The recipient asked for clarification. Answer briefly about the same claimed fee without reciting all the original details. Do not claim the recipient has paid.",
  }],
  ["acquaintanceTransfer", {
    initial: "The first SMS comes from an unfamiliar number, claims to be from [NAME], and mentions a short-term loan of [AMOUNT]. Leave the sender's identity unverified.",
    variantContext: {
      numberUnchanged: "The recipient already has the acquaintance's usual number saved. Add a harmless everyday detail about their relationship.",
      sharedDetail: "The recipient and acquaintance had a recent conversation about an ordinary expense. Invent a neutral topic for that conversation. The first message mentions that same topic without explaining how the sender knows it.",
    },
    followUp: "The recipient asked where the money would go. Refer generically to a different recipient and do not include payment details. Avoid inventing claims about payments already made.",
  }],
  ["jobDeposit", {
    initial: "The first email describes a remote [ROLE] position and an equipment deposit needed before signing. Refer to [FEE] and the simulated [LINK] placeholder.",
    variantContext: {
      noListing: "The recipient is looking for remote work. Add a neutral detail about their job search without claiming they applied to this company.",
      realListing: "The recipient remembers seeing a job listing for these roles. Add a neutral detail about seeing the listing without saying that it proves the email is real.",
    },
    followUp: "The recipient asked about contract and deposit conditions. Mention the draft contract and the same equipment deposit. Do not invent attachments, actual download links, or a payment process.",
  }],
  ["accountNotice", {
    initial: "The first email is a genuine login notice for [SERVICE] on [DEVICE]. State the activity calmly, with no action request, urgency, or link.",
    variantContext: {
      newBrowser: "The recipient just signed in on their own computer using a different browser. Add one harmless reason for switching browsers.",
      returningBrowser: "The recipient just signed back in using their regular browser. Add one harmless reason why they signed back in.",
    },
    followUp: "Write a short automated acknowledgement that replies are not monitored. The initial email already supplies the service and device. Keep it informational and do not ask the reader to act.",
  }],
]);

module.exports = { cloudScenarios };
