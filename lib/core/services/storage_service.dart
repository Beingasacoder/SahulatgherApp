import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider =
    Provider<StorageService>((ref) => StorageService());

final cloudinaryServiceProvider = Provider<CloudinaryService>((ref) {
  return CloudinaryService(ref.read(storageServiceProvider));
});

class CloudinaryUploadResult {
  final String url;
  final String publicId;

  const CloudinaryUploadResult({
    required this.url,
    required this.publicId,
  });
}

class CloudinaryService {
  final StorageService _storageService;
  CloudinaryService(this._storageService);

  Future<CloudinaryUploadResult> uploadImage(
    File file, {
    String folder = 'workers/docs',
  }) {
    return _storageService.uploadToCloudinaryWithResult(file, folder: folder);
  }
}

class StorageService {
  static const String cloudName = 'dpbjpf7bj';
  static const String uploadPreset = 'SahulatGher';

  /// Primary Cloudinary Upload Function with full Result (url + publicId)
  Future<CloudinaryUploadResult> uploadToCloudinaryWithResult(
    File file, {
    String? folder,
    String? customFileName,
  }) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 35);

    try {
      final boundary =
          '----SahulatGherBoundary${DateTime.now().millisecondsSinceEpoch}';
      final url =
          Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload');
      final request = await client.postUrl(url);
      request.headers
          .set('content-type', 'multipart/form-data; boundary=$boundary');

      final bodyBytes = <int>[];
      void addString(String s) => bodyBytes.addAll(utf8.encode(s));

      // 1. Upload Preset (Unsigned)
      addString('--$boundary\r\n');
      addString('Content-Disposition: form-data; name="upload_preset"\r\n\r\n');
      addString('$uploadPreset\r\n');

      // 2. Folder categorization
      if (folder != null && folder.isNotEmpty) {
        addString('--$boundary\r\n');
        addString('Content-Disposition: form-data; name="folder"\r\n\r\n');
        addString('sahulatgher/$folder\r\n');
      }

      // 3. File binary data
      final fileName =
          customFileName ?? file.path.split(Platform.pathSeparator).last;
      final ext = fileName.split('.').last.toLowerCase();
      String contentType = 'image/jpeg';
      if (ext == 'png') {
        contentType = 'image/png';
      } else if (ext == 'pdf') {
        contentType = 'application/pdf';
      } else if (ext == 'webp') {
        contentType = 'image/webp';
      }

      addString('--$boundary\r\n');
      addString(
          'Content-Disposition: form-data; name="file"; filename="$fileName"\r\n');
      addString('Content-Type: $contentType\r\n\r\n');
      bodyBytes.addAll(await file.readAsBytes());
      addString('\r\n--$boundary--\r\n');

      request.contentLength = bodyBytes.length;
      request.add(bodyBytes);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(responseBody) as Map<String, dynamic>;
        final secureUrl = json['secure_url'] as String?;
        final publicId = json['public_id'] as String? ?? '';
        if (secureUrl != null && secureUrl.isNotEmpty) {
          debugPrint('Cloudinary Upload Success: $secureUrl (publicId: $publicId)');
          return CloudinaryUploadResult(url: secureUrl, publicId: publicId);
        }
      }

      debugPrint(
          'Cloudinary Upload Error (${response.statusCode}): $responseBody');
      throw Exception('Cloudinary upload failed: HTTP ${response.statusCode}');
    } finally {
      client.close();
    }
  }

  /// Primary Cloudinary Upload Function
  /// Uploads any file (Images: JPG, PNG, WEBP, or Documents: PDF, etc.) to Cloudinary.
  /// Automatically detects file type and returns the secure HTTPS URL.
  Future<String> uploadToCloudinary(
    File file, {
    String? folder,
    String? customFileName,
  }) async {
    final res = await uploadToCloudinaryWithResult(
      file,
      folder: folder,
      customFileName: customFileName,
    );
    return res.url;
  }

  // Profile Picture Upload
  Future<String> uploadProfilePicture(String uid, File file) async {
    return await uploadToCloudinary(
      file,
      folder: 'profiles',
      customFileName: 'profile_$uid.jpg',
    );
  }

  // CNIC (Front / Back) Upload
  Future<String> uploadCnic(String uid, File file) async {
    return await uploadToCloudinary(
      file,
      folder: 'cnic',
      customFileName: 'cnic_$uid.jpg',
    );
  }

  // Certificates & Degrees (Image / PDF)
  Future<String> uploadCertificate(String uid, File file) async {
    return await uploadToCloudinary(
      file,
      folder: 'certificates',
      customFileName: 'cert_$uid',
    );
  }

  // Job Photos & Work Proof
  Future<String> uploadJobPhoto(String bookingId, File file) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return await uploadToCloudinary(
      file,
      folder: 'jobs',
      customFileName: 'job_${bookingId}_$timestamp.jpg',
    );
  }

  // Worker Verification Documents (CNIC Front, CNIC Back, Certificate, Selfie)
  Future<String> uploadWorkerDocument({
    required String workerId,
    required String documentType,
    required File file,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = file.path.split('.').last;
    return await uploadToCloudinary(
      file,
      folder: 'worker_verification',
      customFileName: '${documentType}_${workerId}_$timestamp.$ext',
    );
  }

  // Business Documents (NTN, Registration, Address, CNIC)
  Future<String> uploadBusinessDocument({
    required String businessId,
    required String documentType,
    required File file,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = file.path.split('.').last;
    return await uploadToCloudinary(
      file,
      folder: 'business_verification',
      customFileName: '${documentType}_${businessId}_$timestamp.$ext',
    );
  }

  // Invoices PDF / Raw Documents
  Future<String> uploadInvoicePdf({
    required String invoiceId,
    required File file,
  }) async {
    return await uploadToCloudinary(
      file,
      folder: 'invoices',
      customFileName: 'invoice_$invoiceId.pdf',
    );
  }

  // Portfolio Images
  Future<String> uploadPortfolioImage({
    required String workerId,
    required File file,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return await uploadToCloudinary(
      file,
      folder: 'portfolio',
      customFileName: 'portfolio_${workerId}_$timestamp.jpg',
    );
  }

  Future<void> deleteFile(String downloadUrl) async {
    // Cloudinary unsigned deletes are restricted for security.
    // Files remain securely in Cloudinary storage without Firebase charges.
  }
}
