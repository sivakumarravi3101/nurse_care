import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/cloudinary_upload/model/cloudinary_response.dart';
import 'package:nurse_care/cloudinary_upload/provider/cloudinary_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/profile/constant/field_name.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/pdf_viewer.dart';
import 'package:nurse_care/utils/core_utils.dart';

class MedicalHistoryPage extends ConsumerStatefulWidget {
  const MedicalHistoryPage({super.key});
  static const String path = '/medical_history';
  @override
  ConsumerState<MedicalHistoryPage> createState() => _MedicalHistoryPageState();
}

class _MedicalHistoryPageState extends ConsumerState<MedicalHistoryPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userdetailsProvider.notifier).getUserProfileInfo();
    });
  }

  Future<CloudinaryResponse> uploadDocument(bool isTamil) async {
    CloudinaryResponse? response;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
        allowMultiple: true,
      );
      if (result != null) {
        PlatformFile platformFile = result.files.first;
        String? filePath = platformFile.path;
        // String? fileName = platformFile.name;
        if (filePath != null && filePath.contains('.pdf')) {
          final data = await ref
              .read(cloudinaryProvider.notifier)
              .uploadDocument(filePath);
          response = data;
          return data;
        } else {
          CoreUtils.showtoast(
            context,
            isTamil
                ? "கோப்பு pdfல் இருக்க வேண்டும்"
                : 'file should be in pdf format',
            Colors.red,
          );
          debugPrint('file path is null');
        }
      } else {
        debugPrint('file path picking is cancel');
      }
      //Todo implement the upload document function
    } catch (e) {
      debugPrint('error occur on upload file using file picker  $e');
    }
    return response ??
        CloudinaryResponse(
          publicId: '',
          secureUrl: '',
          format: '',
          bytes: 0,
          displayName: '',
        );
  }

  @override
  Widget build(BuildContext context) {
    final doc = ref.watch(cloudinaryProvider);
    final state = ref.watch(userdetailsProvider);
    final isTamil = ref.watch(languageProvider);
    final data = state.updateUser;
    final isLoading = state.isLoading ?? false;
    final documentUpload = doc.isLoading ?? false;
    return Scaffold(
      body:
          isLoading
              ? Center(child: AppLoader(animation: Media.loader))
              : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          spacing: 4,
                          children: [
                            GestureDetector(
                              onTap: () => context.pop(),
                              child: Container(
                                width: 50,
                                height: 46,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                                child: Icon(Icons.arrow_back),
                              ),
                            ),
                            SizedBox(width: 60),
                            Expanded(
                              child: Text(
                                isTamil ? "மருத்துவ வரலாறு" : 'Medical History',
                                style: TextStyles.commonHeading,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _historyCard(
                          context,
                          Icons.warning_amber_rounded,
                          isTamil ? "ஒவ்வாமை" : 'ALLERGIES',
                          data?.allergies ?? [],
                          0.3,
                          isTamil ? "சேர்க்க" : 'ADD ALLERGIES',
                          FieldName.allergies,
                          ref,
                          isLoading,
                          false,
                          isTamil,
                        ),
                        SizedBox(height: 12),
                        _historyCard(
                          context,
                          Icons.medication,
                          isTamil
                              ? "தற்போதைய மருந்துகள்"
                              : 'CURRENT MEDICATIONS',
                          data?.currentMedications ?? [],
                          0.3,
                          isTamil ? "சேர்க்க" : "ADD MEDICATIONS",
                          FieldName.medications,
                          ref,
                          isLoading,
                          false,
                          isTamil,
                        ),
                        SizedBox(height: 12),
                        _historyCard(
                          context,
                          Icons.description,
                          isTamil ? "மருத்துவ ஆவணங்கள்" : 'MEDICAL DOCUMENTS',
                          data?.medicalHistory
                                  ?.map((e) => e.displayName.toString())
                                  .toList() ??
                              [],
                          0.3,
                          isTamil ? "சேர்க்க" : 'UPLOAD NEW DOCUMENT',
                          FieldName.history,
                          ref,
                          documentUpload,
                          true,
                          isTamil,
                        ),
                        SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }

  Widget _historyCard(
    BuildContext context,
    IconData icon,
    String title,
    List<String> medicalData,
    num containerHeight,
    String buttonText,
    String fieldName,
    WidgetRef ref,
    bool? isLoading,
    bool? isUrl,
    bool isTamil,
  ) {
    return Container(
      width: context.width,
      height: context.height * containerHeight,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.grey,
            offset: Offset(1, 0.8),
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.deepOrangeAccent),
              Text(title, style: TextStyles.medicalHistoryCardTitle),
            ],
          ),
          Expanded(
            child: Stack(
              children: [
                medicalData.length == 0
                    ? Center(
                      child:
                          isUrl ?? false
                              ? Text(
                                isTamil
                                    ? "கோப்புகளைப் பதிவேற்றவும்"
                                    : 'Upload files',
                              )
                              : Text(
                                isTamil
                                    ? "தயவுசெய்து தரவைச் சேர்க்கவும்"
                                    : 'Please Add Data',
                              ),
                    )
                    : SizedBox(
                      height: 150,
                      child: ListView.builder(
                        itemCount: medicalData.length,
                        itemBuilder: (context, index) {
                          final data = medicalData[index];
                          final label = ref.watch(profileNameProvider(data));
                          final isMedicalDoc = fieldName == FieldName.history;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 30,
                            ),
                            child: Row(
                              children: [
                                Text('-', style: TextStyles.commonHeading),
                                Expanded(
                                  child: GestureDetector(
                                    onTap:
                                        isLoading ?? false
                                            ? null
                                            : () async {
                                              if (isMedicalDoc) {
                                                final userDocs =
                                                    ref
                                                        .read(
                                                          userdetailsProvider,
                                                        )
                                                        .updateUser
                                                        ?.medicalHistory ??
                                                    [];

                                                // Make sure we have a valid URL
                                                final docUrl =
                                                    userDocs[index].url;
                                                final docName =
                                                    userDocs[index]
                                                        .displayName ??
                                                    'Document';

                                                if (docUrl != null &&
                                                    docUrl.isNotEmpty) {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder:
                                                          (_) => PdfPreviewPage(
                                                            pdfUrl: docUrl,
                                                            title: docName,
                                                          ),
                                                    ),
                                                  );
                                                } else {
                                                  CoreUtils.showtoast(
                                                    context,
                                                    'Document URL not found',
                                                    Colors.red,
                                                  );
                                                }
                                              }
                                            },
                                    child: Text(
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      isTamil ? label.value.toString() : data,
                                      style:
                                          isUrl ?? false
                                              ? TextStyle(
                                                decoration:
                                                    TextDecoration.underline,
                                                color: Colors.blueAccent,
                                                fontSize: 18,
                                              )
                                              : TextStyles.profiledetailsValue,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    final confirm =
                                        await showDeleteConfirmationDialog(
                                          context,
                                          fieldName,
                                          isTamil,
                                        );
                                    if (confirm) {
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .deleteItemsByIndex(index, fieldName);

                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .getUserProfileInfo();
                                      if (mounted) return;
                                      CoreUtils.showtoast(
                                        context,
                                        '$fieldName Data is Deleted Successfully',
                                        Colors.green,
                                      );
                                    } else {
                                      debugPrint('User cancelled deletion');
                                    }
                                  },
                                  child: Icon(
                                    Icons.delete,
                                    color: Colors.red.shade400,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                // ✅ Add Button
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: context.width * 0.8,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: ColorsTheme.elevatedButtonColor,
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsTheme.elevatedButtonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed:
                          isLoading ?? false
                              ? null
                              : () async {
                                if (fieldName == FieldName.allergies) {
                                  // Add allergy
                                  showStringInputDialog(
                                    isTamil: isTamil,
                                    context: context,
                                    title:
                                        isTamil
                                            ? "அலர்ஜியைச் சேர்க்கவும்"
                                            : 'Add Allergy',
                                    hintText:
                                        isTamil ? "" : 'Enter allergy name',
                                    onSave: (value) async {
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .updateAllergies(value, fieldName);
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .getUserProfileInfo();
                                      CoreUtils.showtoast(
                                        context,
                                        isTamil
                                            ? "$fieldNameதரவு வெற்றிகரமாக சேர்க்கப்பட்டது"
                                            : '$fieldName Data is Added Successfully',
                                        Colors.green,
                                      );
                                    },
                                  );
                                } else if (fieldName == FieldName.medications) {
                                  // Add medication
                                  showStringInputDialog(
                                    isTamil: isTamil,
                                    context: context,
                                    title:
                                        isTamil
                                            ? "மருந்துகளைச் சேர்க்கவும்"
                                            : 'Add Medication',
                                    hintText: 'Enter medication name',
                                    onSave: (value) async {
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .updateAllergies(value, fieldName);
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .getUserProfileInfo();
                                      CoreUtils.showtoast(
                                        context,
                                        isTamil
                                            ? "$fieldNameதரவு வெற்றிகரமாக சேர்க்கப்பட்டது"
                                            : '$fieldName Data is Added Successfully',
                                        Colors.green,
                                      );
                                    },
                                  );
                                } else if (fieldName == FieldName.history) {
                                  // Upload medical document
                                  final result = await uploadDocument(isTamil);
                                  final medicalDoc = MedicalHistory(
                                    displayName: result.displayName,
                                    url: result.secureUrl,
                                  );
                                  if (!context.mounted) return;
                                  if (result.displayName.isEmpty ||
                                      result.secureUrl.isEmpty) {
                                    return;
                                  } else if (result.secureUrl.isNotEmpty ||
                                      result.displayName.isNotEmpty) {
                                    await ref
                                        .read(userdetailsProvider.notifier)
                                        .uploadMedicalDocs(
                                          medicalDoc,
                                          key: 'medicalHistory',
                                        );
                                    await ref
                                        .read(userdetailsProvider.notifier)
                                        .getUserProfileInfo();

                                    CoreUtils.showtoast(
                                      context,
                                      isTamil
                                          ? "$fieldNameதரவு வெற்றிகரமாக சேர்க்கப்பட்டது"
                                          : '$fieldName Document is Added Successfully',
                                      Colors.green,
                                    );
                                    return;
                                  } else {
                                    return;
                                  }
                                }
                              },
                      child:
                          isLoading ?? false
                              ? CoreUtils.buttonLoader(context)
                              : Text(
                                buttonText,
                                style: TextStyles.elevatedButtonTextStyle,
                              ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // 1. Define the separate, reusable function
  void showStringInputDialog({
    required BuildContext context,
    required String title,
    required String hintText,
    String? initialValue, // Used for 'Edit' mode
    required Function(String value) onSave,
    bool isTamil = false,
  }) {
    TextEditingController textController = TextEditingController(
      text: initialValue,
    );

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: hintText,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              // Optional: Allows pressing 'Enter' to submit/save
              if (value.isNotEmpty) {
                onSave(value);
                Navigator.of(dialogContext).pop();
              }
            },
          ),
          actions: <Widget>[
            TextButton(
              child: Text(isTamil ? "ரத்துசெய்" : 'CANCEL'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),

            // 2. SAVE/ADD/UPDATE BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsTheme.elevatedButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(8),
                ),
                minimumSize: Size(context.width * 0.8, 40),
              ),
              child: Text(
                initialValue == null ? 'ADD' : 'UPDATE',
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () {
                final String newString = textController.text.trim();

                if (newString.isNotEmpty) {
                  onSave(newString);
                  Navigator.of(dialogContext).pop();
                } else {
                  // You can add simple inline validation here (e.g., a Toast or Snackbar)
                  // For simplicity, we'll just not close the dialog if empty.
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> showDeleteConfirmationDialog(
    BuildContext context,
    String itemName,
    bool isTamil,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                isTamil ? "நீக்குவதை உறுதிப்படுத்தவும்" : 'Confirm Delete',
              ),
              content: Text(
                isTamil
                    ? "நீங்கள் நிச்சயமாக நீக்க விரும்புகிறீர்களா$itemName'?"
                    : 'Are you sure you want to delete "$itemName"?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false); // cancel
                  },
                  child: Text(isTamil ? "ரத்துசெய்" : 'CANCEL'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsTheme.elevatedButtonColor,
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true); // confirm
                  },
                  child: Text(
                    isTamil ? "நீக்கு" : 'DELETE',
                    style: TextStyles.elevatedButtonTextStyle,
                  ),
                ),
              ],
            );
          },
        ) ??
        false; // if dialog is dismissed, treat as cancel
  }
}
