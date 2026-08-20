import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:async';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/custom_bottom_nav.dart';
import '../home/home_screen.dart';
import '../tickets/my_tickets_screen.dart';
import '../settings/settings_screen.dart';

class SubCategoryScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const SubCategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<SubCategoryScreen> createState() => _SubCategoryScreenState();
}

class _SubCategoryScreenState extends State<SubCategoryScreen> {
  // --- Data States ---
  List subCategories = [];
  Map<String, dynamic>? hod;
  String userName = "Loading...";
  String userId = "...";
  String? selectedSubId;
  bool isLoading = true;
  bool isSubmitting = false;

  // --- Form & Media States ---
  final TextEditingController descController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  // Audio Play/Record States
  FlutterSoundRecorder? _recorder;
  FlutterSoundPlayer? _player;
  bool _isRecorderInit = false;
  bool isPlayingAudio = false;

  File? selectedImage, selectedVideo, selectedAudio;
  bool isRecording = false;
  int recordDuration = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initAudio();
    _loadUserData();
    loadAllData();
    _retrieveLostData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder?.closeRecorder();
    _player?.closePlayer();
    _recorder = null;
    _player = null;
    descController.dispose();
    super.dispose();
  }

  Future<void> _retrieveLostData() async {
    final LostDataResponse response = await _picker.retrieveLostData();
    if (response.isEmpty) return;
    if (response.file != null) {
      setState(() {
        if (response.type == RetrieveType.video)
          selectedVideo = File(response.file!.path);
        else
          selectedImage = File(response.file!.path);
      });
    }
  }

  Future<void> _initAudio() async {
    _recorder = FlutterSoundRecorder();
    _player = FlutterSoundPlayer();
    await Permission.microphone.request();
    await _recorder!.openRecorder();
    await _player!.openPlayer();
    setState(() => _isRecorderInit = true);
  }

  Future<void> _loadUserData() async {
    try {
      final data = await ApiService.getProfile();
      if (mounted && data != null) {
        setState(() {
          userName = data['full_name']?.toString() ?? "User";
          userId = data['id']?.toString() ?? "--";
        });
      }
    } catch (e) {
      print("USER LOAD ERROR: $e");
    }
  }

  Future<void> loadAllData() async {
    try {
      final subs = await ApiService.getSubCategories(widget.categoryId);
      final hodData = await ApiService.getHod(widget.categoryId);
      setState(() {
        subCategories = subs;
        hod = hodData;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // --- 🎤 Audio Logic ---
  Future<void> _startRecording() async {
    if (!_isRecorderInit) return;
    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/rec_${DateTime.now().millisecondsSinceEpoch}.aac';
    await _recorder!.startRecorder(toFile: path, codec: Codec.aacADTS);
    setState(() {
      isRecording = true;
      recordDuration = 0;
    });
    _timer = Timer.periodic(
        const Duration(seconds: 1), (t) => setState(() => recordDuration++));
  }

  Future<void> _stopRecording() async {
    final path = await _recorder!.stopRecorder();
    _timer?.cancel();
    setState(() {
      isRecording = false;
      if (path != null) selectedAudio = File(path);
    });
  }

  Future<void> _toggleAudioPreview() async {
    if (selectedAudio == null) return;
    if (isPlayingAudio) {
      await _player!.stopPlayer();
      setState(() => isPlayingAudio = false);
    } else {
      setState(() => isPlayingAudio = true);
      await _player!.startPlayer(
        fromURI: selectedAudio!.path,
        whenFinished: () => setState(() => isPlayingAudio = false),
      );
    }
  }

  // --- 📸 Media Features ---
  Future<void> _pickMedia(String type, ImageSource source) async {
    try {
      final XFile? file = type == 'image'
          ? await _picker.pickImage(source: source, imageQuality: 50)
          : await _picker.pickVideo(source: source);
      if (file != null) {
        setState(() {
          if (type == 'image')
            selectedImage = File(file.path);
          else
            selectedVideo = File(file.path);
        });
      }
    } catch (e) {
      _showSnackBar("Failed to pick media", isError: true);
    }
  }

  // --- 🚀 Submit Ticket ---
  Future<void> _submitTicket() async {
    if (selectedSubId == null || descController.text.trim().isEmpty) {
      _showSnackBar("Please select issue and add description", isError: true);
      return;
    }
    setState(() => isSubmitting = true);
    try {
      final res = await ApiService.createTicket(
        categoryId: widget.categoryId,
        subcategoryId: int.parse(selectedSubId!),
        description: descController.text,
        image: selectedImage,
        video: selectedVideo,
        audio: selectedAudio,
      );
      if (res['success'])
        _showSuccessDialog(res['ticket_code']);
      else
        _showSnackBar(res['message'], isError: true);
    } catch (e) {
      _showSnackBar("Network Error");
    }
    setState(() => isSubmitting = false);
  }

  // --- File Size Helper ---
  String _getFileSize(File file) {
    try {
      final bytes = file.lengthSync();
      if (bytes >= 1024 * 1024) {
        return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
      } else {
        return "${(bytes / 1024).toStringAsFixed(0)} KB";
      }
    } catch (_) {
      return "-- KB";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFBFBFD),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () => Navigator.pop(context)),
        title: Text(widget.categoryName,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black)),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationBadge(isDark),
                      _buildInfoHeader(isDark),
                      _buildSectionTitle("Issue Category", isDark),
                      _buildDropdown(isDark),
                      _buildSectionTitle("Description", isDark),
                      _buildDescriptionBox(isDark),
                      _buildSectionTitle("Attachments", isDark),
                      _buildAttachmentInfoCard(isDark),
                      const SizedBox(height: 14),
                      _buildMediaButtons(isDark),
                      if (selectedImage != null ||
                          selectedVideo != null ||
                          selectedAudio != null)
                        _buildFilesPreview(isDark),
                      const SizedBox(height: 40),
                      _buildSubmitButton(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
                if (isRecording) _buildRecordingOverlay(isDark),
                if (isSubmitting)
                  Container(
                      color: Colors.black45,
                      child: const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFFD4AF37)))),
              ],
            ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => MyTicketsScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen()),
            );
          }
        },
      ),
    );
  }

  // --- UI Parts ---

  Widget _buildInfoHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161616) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(userName,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text("User ID: #$userId",
                style: const TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text("Concern Person Assigned",
                style: TextStyle(fontSize: 10, color: Colors.grey)),
            Text(hod?['username'] ?? "...",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.amber)),
          ]),
        ],
      ),
    );
  }

  Widget _buildLocationBadge(bool isDark) {
    if (ApiService.scannedLocationName == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 15, bottom: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFD4AF37).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "DETECTED LOCATION",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    color: const Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  ApiService.scannedLocationName!.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text("Verified",
                style: TextStyle(
                    color: Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161616) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          dropdownColor: isDark ? const Color(0xFF161616) : Colors.white,
          value: selectedSubId,
          hint: Text("Choose specific issue...",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
          items: subCategories
              .map((e) => DropdownMenuItem(
                  value: e['id'].toString(),
                  child: Text(e['name'],
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black))))
              .toList(),
          onChanged: (v) => setState(() => selectedSubId = v),
          decoration:
              const InputDecoration(border: InputBorder.none, isDense: true),
        ),
      ),
    );
  }

  Widget _buildDescriptionBox(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161616) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white10 : Colors.grey.shade300),
      ),
      child: TextField(
        controller: descController,
        maxLines: 4,
        style: TextStyle(color: isDark ? Colors.white : Colors.black),
        decoration: const InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.all(15),
            hintText: "Details..."),
      ),
    );
  }

  // --- Attachment Info Card ---
  Widget _buildAttachmentInfoCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFFD4AF37).withOpacity(0.05)
            : const Color(0xFFD4AF37).withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFFD4AF37), size: 15),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _limitChip(Icons.image_rounded, "Image", "5 MB"),
                _limitDivider(),
                _limitChip(Icons.videocam_rounded, "Video", "25 MB"),
                _limitDivider(),
                _limitChip(Icons.mic_rounded, "Audio", "10 MB"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _limitChip(IconData icon, String type, String limit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 13),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              "Max $limit",
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: const Color(0xFFD4AF37),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _limitDivider() {
    return Container(
      height: 24,
      width: 1,
      color: const Color(0xFFD4AF37).withOpacity(0.2),
    );
  }

  Widget _buildMediaButtons(bool isDark) {
    return Row(children: [
      _mBtn(Icons.camera_alt, "Photo", () => _showPicker('image', isDark),
          isDark),
      const SizedBox(width: 10),
      _mBtn(
          Icons.videocam, "Video", () => _showPicker('video', isDark), isDark),
      const SizedBox(width: 10),
      _mBtn(isRecording ? Icons.stop_circle : Icons.mic, "Audio",
          () => isRecording ? _stopRecording() : _startRecording(), isDark,
          color: isRecording ? Colors.red : null),
    ]);
  }

  Widget _mBtn(IconData i, String l, VoidCallback t, bool d, {Color? color}) {
    return Expanded(
        child: InkWell(
            onTap: t,
            child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                    color: d ? const Color(0xFF161616) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10)),
                child: Column(children: [
                  Icon(i, color: color ?? const Color(0xFFD4AF37), size: 28),
                  Text(l, style: GoogleFonts.poppins(fontSize: 10))
                ]))));
  }

  // --- Premium Files Preview ---
  Widget _buildFilesPreview(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          if (selectedImage != null)
            _buildAttachmentCard(
              icon: Icons.image_rounded,
              label: "Image",
              fileSize: _getFileSize(selectedImage!),
              onTap: () => _showImgPreview(selectedImage!),
              onRemove: () => setState(() => selectedImage = null),
            ),
          if (selectedVideo != null)
            _buildAttachmentCard(
              icon: Icons.videocam_rounded,
              label: "Video",
              fileSize: _getFileSize(selectedVideo!),
              onTap: () => _showVidPreview(selectedVideo!),
              onRemove: () => setState(() => selectedVideo = null),
            ),
          if (selectedAudio != null)
            _buildAttachmentCard(
              icon: isPlayingAudio
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              label: isPlayingAudio ? "Playing" : "Audio",
              fileSize: _getFileSize(selectedAudio!),
              onTap: _toggleAudioPreview,
              onRemove: () => setState(() => selectedAudio = null),
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentCard({
    required IconData icon,
    required String label,
    required String fileSize,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 100,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.07),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: const Color(0xFFD4AF37).withOpacity(0.32)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withOpacity(0.07),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: const Color(0xFFD4AF37), size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD4AF37),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  fileSize,
                  style: GoogleFonts.poppins(
                    fontSize: 9.5,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: -6,
          top: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingOverlay(bool isDark) {
    return Container(
        color: Colors.black.withOpacity(0.9),
        child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.mic, color: Colors.red, size: 80),
          Text(
              "${(recordDuration ~/ 60).toString().padLeft(2, '0')}:${(recordDuration % 60).toString().padLeft(2, '0')}",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 35,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          ElevatedButton(
              onPressed: _stopRecording,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30))),
              child: const Text("STOP & ATTACH",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white))),
        ])));
  }

  Widget _buildSubmitButton() {
    return SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: isSubmitting ? null : _submitTicket,
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: isSubmitting
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text("SUBMIT COMPLAINT",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white)),
        ));
  }

  void _showImgPreview(File f) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
            backgroundColor: Colors.black,
            child: Stack(children: [
              Center(child: Image.file(f)),
              Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context)))
            ])));
  }

  void _showVidPreview(File f) {
    showDialog(context: context, builder: (_) => VideoPreview(file: f));
  }

  void _showPicker(String t, bool d) {
    showModalBottomSheet(
        context: context,
        backgroundColor: d ? const Color(0xFF161616) : Colors.white,
        builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text("Camera"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(t, ImageSource.camera);
                  }),
              ListTile(
                  leading: const Icon(Icons.image),
                  title: const Text("Gallery"),
                  onTap: () {
                    Navigator.pop(context);
                    _pickMedia(t, ImageSource.gallery);
                  }),
            ]));
  }

  Widget _buildSectionTitle(String t, bool d) => Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 10, left: 5),
      child: Text(t,
          style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: d ? Colors.amber[400] : Colors.amber[800])));

  void _showSnackBar(String m, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(m),
          backgroundColor: isError ? Colors.red : Colors.green));

  void _showSuccessDialog(String c) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Icon(Icons.check_circle,
                    color: Colors.green, size: 50),
                content: Text("Success!\nID: $c",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text("OK"))
                ]));
  }
}

// PROFESSIONAL VIDEO PREVIEW WITH PLAY/PAUSE UI
class VideoPreview extends StatefulWidget {
  final File file;
  const VideoPreview({super.key, required this.file});
  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late VideoPlayerController _controller;
  bool _showIcon = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(
      widget.file,
      viewType: VideoViewType.platformView,
    )..initialize().then((_) async {
        await _controller.setLooping(true);
        setState(() {});
      });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
        backgroundColor: Colors.black,
        child: Stack(alignment: Alignment.center, children: [
          if (_controller.value.isInitialized)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: 500,
                    maxWidth: double.infinity,
                  ),
                  color: Colors.black,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                ),
              ),
            ),
          GestureDetector(
              onTap: () {
                setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                  _showIcon = true;
                });
                Timer(const Duration(milliseconds: 800), () {
                  if (mounted) setState(() => _showIcon = false);
                });
              },
              child: Container(
                  color: Colors.transparent,
                  child: Center(
                      child: AnimatedOpacity(
                          opacity: _showIcon ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                              _controller.value.isPlaying
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                              size: 70,
                              color: Colors.white))))),
          Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context))),
        ]));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
