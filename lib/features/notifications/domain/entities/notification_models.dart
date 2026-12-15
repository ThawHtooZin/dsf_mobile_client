Uri? trustedNoticeUrl(String? raw, String origin) {
  if (raw == null) return null;
  final uri = Uri.tryParse(raw);
  final trusted = Uri.tryParse(origin);
  if (uri == null ||
      trusted == null ||
      !uri.hasAuthority ||
      uri.userInfo.isNotEmpty ||
      !{'http', 'https'}.contains(uri.scheme) ||
      !trusted.hasAuthority ||
      !{'http', 'https'}.contains(trusted.scheme) ||
      uri.origin != trusted.origin) {
    return null;
  }
  return uri;
}

class DonationNotice {
  const DonationNotice({
    required this.id,
    required this.createdAt,
    required this.type,
    required this.status,
    this.readAt,
    this.donationId,
    this.reason,
    this.slipUrl,
    this.previewUrls = const {},
    this.downloadUrls = const {},
  });
  final String id, type, status;
  final DateTime createdAt;
  final DateTime? readAt;
  final int? donationId;
  final String? reason, slipUrl;
  final Map<String, String> previewUrls, downloadUrls;
  bool get unread => readAt == null;
  bool get isApproved => type == 'donation_status' && status == 'approved';
  bool get isPending => type == 'donation_status' && status == 'pending';
  bool get isRejected => type == 'donation_status' && status == 'rejected';

  factory DonationNotice.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json['data'] as Map? ?? {});
    Map<String, String> links(String key, String? fallback) {
      final raw = data[key];
      final result = <String, String>{};
      if (raw is Map) {
        for (final e in raw.entries) {
          if (e.key is String && e.value is String) {
            result[e.key as String] = e.value as String;
          }
        }
      }
      if (result.isEmpty && fallback != null) {
        final url = data[fallback];
        if (url is String) result[data['language'] == 'en' ? 'en' : 'my'] = url;
      }
      return result;
    }

    return DonationNotice(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] == null
          ? null
          : DateTime.parse(json['read_at'] as String),
      type: data['type'] as String? ?? '',
      status: data['status'] as String? ?? '',
      donationId: int.tryParse(data['donation_id']?.toString() ?? ''),
      reason: data['rejection_reason'] as String?,
      slipUrl: data['slip_url'] as String?,
      previewUrls: links(
        'certificate_preview_urls',
        data['certificate_preview_url'] != null
            ? 'certificate_preview_url'
            : 'certificate_url',
      ),
      downloadUrls: links(
        'certificate_download_urls',
        'certificate_download_url',
      ),
    );
  }

  DonationNotice markedRead(DateTime time) => DonationNotice(
    id: id,
    createdAt: createdAt,
    readAt: time,
    type: type,
    status: status,
    donationId: donationId,
    reason: reason,
    slipUrl: slipUrl,
    previewUrls: previewUrls,
    downloadUrls: downloadUrls,
  );
}

class NoticePage {
  const NoticePage(this.items, this.page, this.lastPage);
  final List<DonationNotice> items;
  final int page, lastPage;
}
