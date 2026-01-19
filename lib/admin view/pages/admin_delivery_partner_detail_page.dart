import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../delivery view/models/delivery_person_model.dart';
import '../services/admin_delivery_partner_service.dart';

class AdminDeliveryPartnerDetailPage extends StatefulWidget {
  final DeliveryPartnerModel partner;

  const AdminDeliveryPartnerDetailPage({
    super.key,
    required this.partner,
  });

  @override
  State<AdminDeliveryPartnerDetailPage> createState() =>
      _AdminDeliveryPartnerDetailPageState();
}

class _AdminDeliveryPartnerDetailPageState
    extends State<AdminDeliveryPartnerDetailPage> {
  final _service = AdminDeliveryPartnerService();
  final _reasonCtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final p = widget.partner;

    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section("Basic Info", [
              Text("Phone: ${p.phone}"),
              Text("Age: ${p.age}"),
              Text("Email: ${p.email ?? "-"}"),
            ]),

            _section("Document Verification", [
              const Text("Aadhaar (Mandatory)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.aadhaarImages),

              const SizedBox(height: 12),

              const Text("Driving License (Mandatory)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.drivingLicenseImages),

              if (p.documentVerification.drivingLicenseImages.isEmpty &&
                  p.documentVerification.dlNotAvailableReason != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    "Reason: ${p.documentVerification.dlNotAvailableReason}",
                    style: const TextStyle(color: Colors.orange),
                  ),
                ),

              const Divider(height: 24),

              const Text("PAN Card (Optional)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.panImages),

              const SizedBox(height: 12),

              const Text("Police Verification (Optional)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.policeVerificationImages),

              const SizedBox(height: 12),

              const Text("Vehicle RC (Optional)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.rcImages),

              const SizedBox(height: 12),

              const Text("Insurance (Optional)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              _imageGrid(p.documentVerification.insuranceImages),

              const SizedBox(height: 20),

              _approveRejectButtons(
                approved: p.documentVerification.isVerified,
                onApprove: () =>
                    _service.approveDocuments(p.partnerId),
                onReject: () => _reject(() =>
                    _service.rejectDocuments(
                      p.partnerId,
                      _reasonCtl.text,
                    )),
              ),
            ]),

            _section("Face Verification", [
              if (p.faceVerification.faceVideoUrl != null)
                _FaceVideoPlayer(
                  url: p.faceVerification.faceVideoUrl!,
                ),
              _approveRejectButtons(
                approved: p.faceVerification.isVerified,
                onApprove: () =>
                    _service.approveFace(p.partnerId),
                onReject: () =>
                    _reject(() => _service.rejectFace(
                      p.partnerId,
                      _reasonCtl.text,
                    )),
              ),
            ]),

            if (p.documentVerification.isVerified &&
                p.faceVerification.isVerified)
              Center(
                child: ElevatedButton(
                  onPressed: () =>
                      _service.activatePartner(p.partnerId),
                  child: const Text("Activate Partner"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...children,
        const Divider(height: 32),
      ],
    );
  }

  Widget _approveRejectButtons({
    required bool approved,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    if (approved) {
      return const Text("✔ Approved",
          style: TextStyle(color: Colors.green));
    }

    return Row(
      children: [
        ElevatedButton(onPressed: onApprove, child: const Text("Approve")),
        const SizedBox(width: 12),
        OutlinedButton(
            onPressed: onReject, child: const Text("Reject")),
      ],
    );
  }

  void _reject(VoidCallback action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Rejection Reason"),
        content: TextField(
          controller: _reasonCtl,
          decoration:
          const InputDecoration(hintText: "Enter reason"),
        ),
        actions: [
          TextButton(onPressed: Navigator.of(context).pop, child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              action();
              Navigator.pop(context);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
  Widget _imageGrid(List<String> urls) {
    if (urls.isEmpty) {
      return const Text(
        "Not uploaded",
        style: TextStyle(color: Colors.grey),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: urls
          .map(
            (url) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            height: 100,
            width: 100,
            fit: BoxFit.cover,
          ),
        ),
      )
          .toList(),
    );
  }
}

/// SIMPLE VIDEO PLAYER
class _FaceVideoPlayer extends StatefulWidget {
  final String url;

  const _FaceVideoPlayer({required this.url});

  @override
  State<_FaceVideoPlayer> createState() => _FaceVideoPlayerState();
}

class _FaceVideoPlayerState extends State<_FaceVideoPlayer> {
  late VideoPlayerController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ctl.value.isInitialized) {
      return const CircularProgressIndicator();
    }
    return AspectRatio(
      aspectRatio: _ctl.value.aspectRatio,
      child: VideoPlayer(_ctl),
    );
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }
}