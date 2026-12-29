class DocumentSharing {
  final String? heading;
  final String? content;
  List<DocumentContent>? subContent;
  DocumentSharing({this.content, this.heading, this.subContent});
}

class DocumentContent {
  final String? subContent;
  DocumentContent({this.subContent});
}

List<DocumentSharing> content = [
  DocumentSharing(
    heading: "1. Documents to be Shared",
    content: "",
    subContent: subContents1,
  ),
  DocumentSharing(
    heading: "2. Scope of Access",
    content: "",
    subContent: subContents2,
  ),
  DocumentSharing(
    heading: "3. Safety and Confidentiality",
    content: "",
    subContent: subContents3,
  ),
  DocumentSharing(
    heading: "4. Right to Withdraw Consent",
    content: "",
    subContent: subContents4,
  ),
  DocumentSharing(heading: "Purpose", content: "", subContent: subContents5),
];

List<DocumentContent> subContents1 = [
  DocumentContent(
    subContent:
        "Medical Records and History: Relevant conditions, allergies, and ongoing treatments.",
  ),
  DocumentContent(
    subContent:
        "Prescriptions: Current medication lists and dosage instructions.",
  ),
  DocumentContent(
    subContent:
        "Care Plan Notes: Any personal notes or instructions related to your specific care needs.",
  ),
  DocumentContent(
    subContent:
        "Vitals History: Recent blood pressure, temperature, or other metrics recorded in the app.",
  ),
];
List<DocumentContent> subContents2 = [
  DocumentContent(
    subContent:
        "Who Accesses: Only the specific nurse (identified by their ID) who has been approved and booked for your current appointment will have access.",
  ),
  DocumentContent(
    subContent:
        "When Access Occurs: Access begins only after the appointment is confirmed (booked) and ends 24 hours after the appointment is marked as Completed.",
  ),
  DocumentContent(
    subContent:
        "Use of Information: The information will be used solely for the purpose of preparing for and providing the agreed-upon care service during this specific appointment.",
  ),
];
List<DocumentContent> subContents3 = [
  DocumentContent(
    subContent:
        "Professional Obligation: The nurse is bound by professional ethical standards and the terms of service of the Nurse Care App to maintain the confidentiality of your health information.",
  ),
  DocumentContent(
    subContent:
        "Data Security: All data transmission and storage within the app are secured using industry-standard encryption protocols to protect your privacy.",
  ),
];
List<DocumentContent> subContents4 = [
  DocumentContent(
    subContent:
        "Withdrawal: You have the right to withdraw this consent at any time before the appointment begins. You can do this by cancelling the booking or contacting support.",
  ),
  DocumentContent(
    subContent:
        "Consequence of Withdrawal: If you withdraw consent or decline to share documents, the nurse may need to cancel the appointment if they determine they cannot provide safe care without the necessary background information. You may be required to re-explain all necessary information verbally.",
  ),
];

List<DocumentContent> subContents5 = [
  DocumentContent(
    subContent:
        "This consent is required to allow the nurse assigned to your appointment to access essential medical documentation you upload to provide the safest and most effective care.",
  ),
  DocumentContent(
    subContent:
        "By clicking the checkBox above, you grant the assigned nurse temporary access to the following documents and information you have uploaded within the Nurse Care App.",
  ),
];
