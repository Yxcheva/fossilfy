import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';
import '../../models/fossil_model.dart';
import 'widgets/common_widgets.dart';

class EditFossilScreen extends StatefulWidget {
  final FossilModel fossil;
  const EditFossilScreen({super.key, required this.fossil});

  @override
  State<EditFossilScreen> createState() => _EditFossilScreenState();
}

class _EditFossilScreenState extends State<EditFossilScreen> {
  late final TextEditingController _name;
  late final TextEditingController _comments;
  final FirestoreService _firestoreService = FirestoreService();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _commentsFocusNode = FocusNode();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: widget.fossil.correctedName ?? widget.fossil.name,
    );
    _comments = TextEditingController(
      text: widget.fossil.expertComments ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _comments.dispose();
    _nameFocusNode.dispose();
    _commentsFocusNode.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    _nameFocusNode.unfocus();
    _commentsFocusNode.unfocus();
    FocusScope.of(context).unfocus();
  }

  Future<void> _confirm() async {
    _dismissKeyboard();
    
    final correctedName = _name.text.trim();
    final comments = _comments.text.trim();

    if (correctedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? expertId = FirebaseAuth.instance.currentUser?.uid;
      if (expertId == null) throw 'Not logged in';

      await _firestoreService.markAsReviewed(
        fossilId: widget.fossil.id,
        expertId: expertId,
        correctedName: correctedName,
        expertComments: comments.isEmpty ? null : comments,
      );

      if (!mounted) return;
      
      final updated = widget.fossil.copyWith(
        correctedName: correctedName,
        expertComments: comments.isEmpty ? null : comments,
        status: 'approved',
        expertId: expertId,
        reviewedAt: DateTime.now(),
      );
      
      Navigator.of(context).pop(updated);
    } catch (e) {
      setState(() => _isSaving = false);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _dismissKeyboard,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back,
                      onTap: () {
                        _dismissKeyboard();
                        Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: _dismissKeyboard,
                  behavior: HitTestBehavior.opaque,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _dismissKeyboard,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: AspectRatio(
                              aspectRatio: 16 / 11,
                              child: Image.network(
                                widget.fossil.imageUrls.first,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image, size: 50),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Name of fossil',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SoftTextField(
                          controller: _name,
                          hint: 'Input name here',
                          focusNode: _nameFocusNode,
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Additional comments',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SoftTextField(
                          controller: _comments,
                          hint: 'Input comments here',
                          maxLines: 6,
                          focusNode: _commentsFocusNode,
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _isSaving
                ? const Center(child: CircularProgressIndicator())
                : PrimaryButton(label: 'Confirm & Approve', onTap: _confirm),
          ),
        ),
      ),
    );
  }
}
