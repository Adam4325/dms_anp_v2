import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:dms_anp/helpers/database_helper.dart';
import 'package:dms_anp/src/Helper/AnpService.dart';
import 'package:dms_anp/src/Helper/app_navigator_key.dart';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/Helper/attendance_qr_codec.dart';
import 'package:dms_anp/src/Helper/constant.dart';
import 'package:dms_anp/src/loginPage.dart';
import 'package:dms_anp/src/services/dms_session.dart';
import 'package:dms_anp/src/model/NotificationData.dart';
import 'package:dms_anp/src/model/banner_anp.dart';
import 'package:dms_anp/src/pages/DetailMenu.dart';
import 'package:dms_anp/src/pages/FrmAttendance.dart';
import 'package:dms_anp/src/pages/FrmAttendanceAdvance.dart';
import 'package:dms_anp/src/pages/FrmCHK.dart';
import 'package:dms_anp/src/pages/FrmCreateAntrianNewDriver.dart';
import 'package:dms_anp/src/pages/payment/PaymentPage.dart';
import 'package:dms_anp/src/pages/FrmPlayBack.dart';
import 'package:dms_anp/src/pages/FrmSetKmByDriver.dart';
import 'package:dms_anp/src/pages/MapAddress.dart';
import 'package:dms_anp/src/pages/MapHistory.dart';
import 'package:dms_anp/src/pages/driver/FrmStoring.dart';
import 'package:dms_anp/src/pages/driver/FrmAttendanceAdvanceDriver.dart';
import 'package:dms_anp/src/pages/driver/FrmSendLocationPoolDo.dart';
import 'package:dms_anp/src/pages/driver/ListDriverInspeksi.dart';
import 'package:dms_anp/src/pages/driver/RegistrasiNewDriver.dart';
import 'package:dms_anp/src/pages/ViewListDo.dart';
import 'package:dms_anp/src/pages/ViewListDoOpr.dart';
import 'package:dms_anp/src/pages/ViewListRitase.dart';
import 'package:dms_anp/src/pages/ViewPelanggaran.dart';
import 'package:dms_anp/src/pages/ViewProfileUser.dart';
import 'package:dms_anp/src/pages/hrd/ApvRewards.dart';
import 'package:dms_anp/src/pages/FrmFaceEnroll.dart';
import 'package:dms_anp/src/pages/hrd/ListAbsensiKaryawanV1.dart';
import 'package:dms_anp/src/pages/hrd/ListApvFaceEnroll.dart';
import 'package:dms_anp/src/pages/FrmTestScanLogkar.dart';
import 'package:dms_anp/features/hse_inspection/presentation/pages/hse_main_page.dart';
import 'package:dms_anp/src/services/face_enroll_service.dart';
import 'package:dms_anp/src/services/attendance_face_exception_service.dart';
import 'package:dms_anp/src/pages/hrd/frmAssset.dart';
import 'package:dms_anp/src/pages/inventory/FrmWareHouseOpName.dart';
import 'package:dms_anp/src/pages/inventory/ListApprovalOpname.dart';
import 'package:dms_anp/src/pages/inventory/ListInventoryTransNew.dart';
import 'package:dms_anp/src/pages/maintenance/FrmAppItem.dart';
import 'package:dms_anp/src/pages/maintenance/FrmServiceRequestTms.dart';
import 'package:dms_anp/src/pages/maintenance/ViewListWoMCN.dart';
import 'package:dms_anp/src/pages/mekanik/DailyMekanikCheckScreenP2H.dart';
import 'package:dms_anp/src/pages/pie_chart_sample2.dart';
import 'package:dms_anp/src/pages/po/PoHeaderPage.dart';
import 'package:dms_anp/src/pages/pb/PbHeaderPage.dart';
import 'package:dms_anp/src/pages/tuker_point/RewardTabsPage.dart';
import 'package:dms_anp/src/pages/vehicle/FrmRequestMovingUnits.dart';
import 'package:dms_anp/src/pages/vehicle/ViewPhotoVehicle.dart';
import 'package:dms_anp/helpers/app_update_helper.dart';
import 'package:dms_anp/src/services/NotificationServices.dart';
import 'package:dms_anp/src/widgets/user_inactivity_scope.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:local_auth/local_auth.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
// qrscan deprecated - using mobile_scanner; scan stubbed until integrated
import 'package:dms_anp/src/Helper/globals.dart' as globals;
import 'package:unique_identifier/unique_identifier.dart';
import '../../helpers/GpsSecurityChecker.dart';
import '../../helpers/DeveloperModeGuard.dart';
import '../../helpers/sim_phone_guard.dart';
import 'package:dms_anp/src/Helper/scanner_helper.dart';
import 'package:dms_anp/src/Helper/logkar_api_service.dart';
import 'package:dms_anp/src/services/logkar_position_background_service.dart';

import '../flusbar.dart';
import 'FrmAttendanceDriver.dart';
import 'master/FrmMasterMenu.dart';
import 'FrmNonTera.dart';
import 'FrmSetKmByDoMixer.dart';
import 'LiveMaps.dart';
import 'MapHistoryMixer.dart';
import 'ViewListDoMixer.dart';
import 'ViewListStoring.dart';
import 'driver/FrmApprovalReqDriver.dart';
import 'driver/ListDriverInspeksiV2.dart';
import 'maintenance/FrmServiceRequestOprPM.dart';
import 'maintenance/FrmServiceTire.dart';
import 'maintenance/ViewListWoMcByForeMan.dart';
import 'marketing/ListOpenDOCemindo.dart';
import 'marketing/ListOpenDoNC.dart';
import 'mekanik/ListMekanikInspeksiV2.dart';
import 'aduan/AduanMainPage.dart';
import 'package:dms_anp/src/services/AduanService.dart';
import 'driver/ViewListDriverRate.dart';
import '../../helpers/vpn_guard.dart';

class ViewDashboard extends StatefulWidget {
  const ViewDashboard({super.key, this.deviceSyncUsername});

  final String? deviceSyncUsername;

  @override
  _ViewDashboardState createState() => _ViewDashboardState();
}

class _ViewDashboardState extends State<ViewDashboard>
    with SingleTickerProviderStateMixin {
  final NotificationService _notificationService = NotificationService();
  List<NotificationData> _notifications = [];
  StreamSubscription<List<NotificationData>>? _notificationSubscription;
  bool _isDialogShowing = false;
  Set<String> _shownNotificationIds = {};
  Timer? _dialogDebounceTimer;
  bool isMenuForeman = false;
  GlobalKey globalScaffoldKey = GlobalKey<ScaffoldState>();
  GlobalKey globalScaffoldKey2 = GlobalKey<ScaffoldState>();
  Timer? timer;
  Timer? _sessionActiveTimer;
  static const int _sessionCheckIntervalSeconds = 90;
  bool _sessionLogoutInProgress = false;
  String _identifier = '';
  List<AnpService> _anpServiceList = [];
  bool _menuLoaded = false;
  bool _menuRequestFailed = false;
  bool _menuRequestInFlight = false;
  int _menuRetryAttempt = 0;
  Timer? _menuRetryTimer;
  String _dashboardTheme =
      "default"; // Opsi: "custom" (Redesign Baru) atau "default" (UI Lama)

  // Debouncing & guard untuk update status mixer agar driver tidak double tap
  bool _isUpdatingStatusMixer = false;
  int _lastMixerActionTapTimestamp = 0;

  // âœ… ADDED: Variables untuk menu management
  List<AnpService> _mainMenuList = []; // Menu utama (max 8)
  List<AnpService> _additionalMenuList = []; // Menu tambahan
  static const int MAX_MAIN_MENU = 7; // 7 menu + 1 "More" = 8 total

  List<BannerBottom> _bannerList = [];
  List<DetailInfo> _detailInfo = [];
  List data = [];
  List pointDetails = [];
  SharedPreferences? sharedPreferences;
  String spLoginName = '';
  String loginname = '';
  String statusKaryawanInfo = '';
  String login_type = '';
  String ismixer = '';
  String vhcid = '';
  String vhckm = '';
  String vhcnopol = '';
  String locid = '';
  String firstName = '';
  String _userPhotoUrl = '';
  String username = '';
  String cpyid = '';
  String cpyname = '';
  String scanResult = '';
  String simType = '';
  String expireSIM = '';
  String hadir = "";
  String sakit = "";
  String izin = "";
  String cuti = "";
  String storing = "";
  String vhcid_units = '';
  String _message_notif = "Belum ada notifikasi";

  final auth = LocalAuthentication();
  String authorized = " not authorized";
  bool _canCheckBiometric = false;
  List<BiometricType> _availableBiometric = [];
  ProgressDialog? pr;
  var selectedIndexBottom = 0;
  var countNotif = 0;
  int pageIndex = 0;
  bool extended = true;
  List<dynamic> data_list_do = [];
  bool _canScanQrLogkarStandby = false;
  Map<String, dynamic>? _scanQrLogkarStandbyData;
  var status_unit = '';
  int points = 0;
  double _driverAvgRate = 0.0;
  int _driverStarCount = 0;
  int _driverTotalRate = 0;
  int _aduanNotifCount = 0;
  Timer? _aduanNotifTimer;

  // âœ… ADDED: Orange Soft Color Scheme
  static const Color primaryOrange = Color(0xFFFF8A50);
  static const Color lightOrange = Color(0xFFFFB085);
  static const Color paleOrange = Color(0xFFFFF0E6);
  static const Color darkOrange = Color(0xFFE65100);
  static const Color accentOrange = Color(0xFFFF7043);
  static final String _informasiApiUrl =
      GlobalData.baseUrl + 'api/informasi.jsp?method=informasi-driver-v1';

  final ScrollController _runningTextScrollController = ScrollController();
  Timer? _runningTextTimer;
  late final AnimationController _shineController;
  late final Animation<double> _shineAnimation;
  List<String> _runningInfoItems = [];
  bool _isLoadingRunningInfo = false;
  Set<String> _aduanRoleUsers = <String>{};

  String _normalizedStatusKaryawan() => statusKaryawanInfo.trim().toUpperCase();
  bool _isRunningInfoAllowedRole() => true;
  String _runningInfoTypeForRole() {
    final role = _normalizedStatusKaryawan();
    if (loginname == 'DRIVER' || role == 'DRIVER') {
      return 'DRIVER';
    }
    return 'KARYAWAN';
  }

  bool _canManageAttendanceQr() => username == "ADMIN" || getAkses("OP");

  String _attendanceQrRole() => username == "ADMIN" ? "ADMIN" : "OP";

  /// Cek apakah status unit saat ini mengandung "ONGOING"
  /// (contoh format tampilan dashboard: "B 9871 KIN/ ONGOING" atau "B 9871 KIN ONGOING").
  /// Jika ONGOING, driver TIDAK PERLU scan QR code.
  bool _isStatusUnitOngoing([String? extraStatus]) {
    if ((extraStatus ?? '').toUpperCase().contains('ONGOING')) {
      return true;
    }
    if (status_unit.toUpperCase().contains('ONGOING')) {
      return true;
    }
    if (vhcid_units.toUpperCase().contains('ONGOING')) {
      return true;
    }
    for (var i = data.length - 1; i >= 0; i--) {
      final item = data[i];
      if (item is Map && item['name'] == 'status_unit') {
        final st = (item['status'] ?? '').toString().toUpperCase();
        final nopol = (item['nopol'] ?? '').toString().toUpperCase();
        if (st.contains('ONGOING') || nopol.contains('ONGOING')) {
          return true;
        }
      }
    }
    return false;
  }

  /// CLOSE atau SERVICE → wajib Scan QR sebelum absensi MIXER.
  /// Jika ONGOING (cth "B 9871 KIN/ ONGOING") → tidak wajib QR.
  bool _isDriverStatusUnitRequireQr([String? rawStatus]) {
    if (_isStatusUnitOngoing(rawStatus)) {
      debugPrint('Driver status unit ONGOING -> scan QR TIDAK diperlukan');
      return false;
    }

    var status = (rawStatus ?? '').trim().toUpperCase();

    if (status.isEmpty) {
      for (var i = data.length - 1; i >= 0; i--) {
        final item = data[i];
        if (item is Map && item['name'] == 'status_unit') {
          status = (item['status']?.toString() ?? '').trim().toUpperCase();
          break;
        }
      }
    }
    if (status.isEmpty) {
      status = status_unit.trim().toUpperCase();
    }

    // ONGOING → tidak wajib QR
    if (status.contains('ONGOING')) {
      return false;
    }
    // CLOSE / SERVICE / kosong (tidak ada BUJ) → wajib QR
    if (status.isEmpty ||
        status == 'CLOSE' ||
        status.endsWith('CLOSE') ||
        status.contains('CLOSE') ||
        status == 'SERVICE' ||
        status.endsWith('SERVICE') ||
        status.contains('SERVICE')) {
      return true;
    }
    return false;
  }

  /// Ambil status unit terbaru dari API (langsung dipakai, tidak andalkan list `data` lama).
  Future<String> _fetchStatusUnitRaw() async {
    try {
      sharedPreferences ??= await SharedPreferences.getInstance();
      final vhcid = sharedPreferences!.getString('vhcid') ?? '';
      final drvid = sharedPreferences!.getString('drvid') ?? '';
      final url =
          '${GlobalData.baseUrlProd}api/detail_info.jsp?method=status_unit_new&vhcid=$vhcid&drvid=$drvid';
      debugPrint('MIXER status_unit_new: $url');
      final response = await http
          .get(Uri.parse(url), headers: {'Accept': 'application/json'});
      if (response.statusCode != 200) {
        return '';
      }
      final dynamic result = json.decode(response.body);
      if (result is! Map) {
        return '';
      }
      final statusCode = result['status_code']?.toString() ?? '';
      if (statusCode != '200') {
        return '';
      }
      final status = (result['status'] ?? '').toString().trim();
      final nopol = (result['nopol'] ?? '').toString();
      if (mounted) {
        setState(() {
          data.removeWhere((e) => e is Map && e['name'] == 'status_unit');
          data.add({
            'name': 'status_unit',
            'from': '',
            'to': '',
            'status': status,
            'nopol': nopol,
          });
          status_unit = status.isEmpty
              ? ''
              : '${nopol.isEmpty ? '' : '$nopol '}${status.toUpperCase()}';
        });
      }
      debugPrint('MIXER status_unit raw="$status" display="$status_unit"');
      return status;
    } catch (e) {
      debugPrint('MIXER fetch status_unit failed: $e');
      return '';
    }
  }

  Future<bool> _shouldRequireAttendanceQr() async {
    if (_isStatusUnitOngoing()) {
      debugPrint(
          'Driver status_unit ONGOING ($status_unit) -> scan QR TIDAK diperlukan');
      return false;
    }
    final status = await _fetchStatusUnitRaw();
    if (_isStatusUnitOngoing(status)) {
      debugPrint(
          'Driver status API ONGOING ($status) -> scan QR TIDAK diperlukan');
      return false;
    }
    final needQr = _isDriverStatusUnitRequireQr(status);
    debugPrint(
        'requireAttendanceQr=$needQr (status="$status", status_unit="$status_unit")');
    return needQr;
  }

  Future<AttendanceQrResult> _createAttendanceQrData() {
    final issuer = username.trim().isNotEmpty ? username : firstName;
    return AttendanceQrCodec.create(
      issuer: issuer,
      role: _attendanceQrRole(),
    );
  }

  int _remainingQrSeconds(DateTime expiresAt) {
    final remaining = expiresAt.difference(DateTime.now().toUtc()).inSeconds;
    return remaining < 0 ? 0 : remaining;
  }

  Future<void> _showAttendanceQrSheet() async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    if (!_canManageAttendanceQr()) {
      _showAlert(globalScaffoldKey.currentContext ?? context, 0,
          "Anda tidak punya akses", "error");
      return;
    }

    EasyLoading.show(status: 'Generate QR Code...');
    final initialQr = await _createAttendanceQrData();
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    if (!initialQr.success ||
        initialQr.qrData.isEmpty ||
        initialQr.payload == null) {
      _showAlert(
        globalScaffoldKey.currentContext ?? context,
        0,
        initialQr.message.isNotEmpty
            ? initialQr.message
            : "Gagal generate QR Code",
        "error",
      );
      return;
    }

    String qrData = initialQr.qrData;
    DateTime expiresAt = initialQr.payload!.expiresAt;
    int remainingSeconds = _remainingQrSeconds(expiresAt);
    Timer? countdownTimer;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            countdownTimer ??= Timer.periodic(Duration(seconds: 1), (_) {
              final nextRemaining = _remainingQrSeconds(expiresAt);
              setSheetState(() {
                remainingSeconds = nextRemaining;
              });
            });

            final isExpired = remainingSeconds <= 0;
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: primaryOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.qr_code_2,
                              color: primaryOrange, size: 28),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "QR Attendance",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Scan code untuk driver attendance",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 18),
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isExpired
                            ? Colors.grey.shade100
                            : primaryOrange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isExpired
                              ? Colors.grey.shade300
                              : primaryOrange.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Opacity(
                        opacity: isExpired ? 0.35 : 1,
                        child: QrImageView(
                          data: qrData,
                          version: QrVersions.auto,
                          size: 240,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 14),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isExpired
                            ? Colors.red.withValues(alpha: 0.1)
                            : Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isExpired
                            ? "Expired - refresh QR Code"
                            : "Expired dalam ${remainingSeconds}s",
                        style: TextStyle(
                          color: isExpired ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.refresh, color: Colors.white),
                        label: Text(
                          "Refresh QR Code",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () async {
                          EasyLoading.show(status: 'Refresh QR Code...');
                          final nextQr = await _createAttendanceQrData();
                          if (EasyLoading.isShow) {
                            EasyLoading.dismiss();
                          }
                          if (!nextQr.success ||
                              nextQr.qrData.isEmpty ||
                              nextQr.payload == null) {
                            _showAlert(
                              globalScaffoldKey.currentContext ?? context,
                              0,
                              nextQr.message.isNotEmpty
                                  ? nextQr.message
                                  : "Gagal refresh QR Code",
                              "error",
                            );
                            return;
                          }
                          setSheetState(() {
                            qrData = nextQr.qrData;
                            expiresAt = nextQr.payload!.expiresAt;
                            remainingSeconds =
                                _remainingQrSeconds(nextQr.payload!.expiresAt);
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryOrange,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    countdownTimer?.cancel();
  }

  bool _showAduanMenuItem() {
    final s = _normalizedStatusKaryawan();
    if (s == 'DRIVER' || s == 'KARYAWAN') {
      return true;
    }
    return username == 'ADMIN' || getAkses('HR') || getAkses('HD');
  }

  bool _isAduanHandlerForNotif() {
    final u = username.trim().toUpperCase();
    if (u.isEmpty) {
      return false;
    }
    // Notif handler wajib mengikuti role API.
    return _aduanRoleUsers.contains(u);
  }

  Future<void> _refreshAduanRoleUsers() async {
    final users = await AduanService.fetchRoleAksesNotifUsers();
    if (!mounted) {
      return;
    }
    setState(() {
      _aduanRoleUsers = users;
    });
  }

  void _startAduanNotifPoller() {
    _aduanNotifTimer?.cancel();
    if (!_isAduanHandlerForNotif()) {
      if (mounted && _aduanNotifCount != 0) {
        setState(() {
          _aduanNotifCount = 0;
        });
      }
      return;
    }
    _refreshAduanNotifCount();
    _aduanNotifTimer = Timer.periodic(
        const Duration(seconds: 30), (_) => _refreshAduanNotifCount());
  }

  Future<void> _refreshAduanNotifCount() async {
    if (!mounted || !_isAduanHandlerForNotif()) {
      if (mounted && _aduanNotifCount != 0) {
        setState(() {
          _aduanNotifCount = 0;
        });
      }
      return;
    }
    final c = await AduanService.fetchUnreadNotifCount(username);
    if (mounted) {
      final prev = _aduanNotifCount;
      setState(() {
        _aduanNotifCount = c;
      });
      if (c > prev && prev >= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ada $c aduan terbuka menunggu tindakan'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> initUniqueIdentifierState() async {
    String? identifier;
    try {
      identifier = await UniqueIdentifier.serial;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString("androidID", identifier!);
    } catch (latformException) {
      identifier = 'Failed to get Unique Identifier';
    }

    if (!mounted) return;

    setState(() {
      _identifier = identifier!;
    });

  }

  Future<void> _syncDeviceAfterLogin(String expectedUsername) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final account = (prefs.getString('username') ?? '').trim();
      final kryid = (prefs.getString('kryid') ?? '').trim();
      final password = prefs.getString('password') ?? '';
      final imeiid = (await UniqueIdentifier.serial)?.trim() ?? '';
      if (!mounted ||
          expectedUsername != account ||
          (prefs.getString('username') ?? '').trim() != account ||
          (prefs.getString('kryid') ?? '').trim() != kryid ||
          account.isEmpty ||
          kryid.isEmpty ||
          imeiid.isEmpty ||
          (prefs.getString('status_karyawan') ?? '').toUpperCase() != 'KARYAWAN') {
        return;
      }

      await http
          .post(
            Uri.parse('${GlobalData.baseUrl}api/imeiid/update_imeiid.jsp'),
            body: {
              'method': 'update-imeiid-anp',
              'status': 'karyawan',
              'username': account,
              'id': kryid,
              'imeiid': imeiid,
              if (password.isNotEmpty) 'password': password,
            },
          )
          .timeout(const Duration(seconds: 10));
    } catch (error) {
      debugPrint('Sinkronisasi perangkat Dashboard gagal: ${error.runtimeType}');
    }
  }

  Future<int?> _saveQrAbsen({
    required String empid,
    required String qrData,
    String? lon,
    String? lat,
    String? apiLokar,
  }) async {
    if (!globals.isApiLokarRUN) {
      return 200;
    }
    final params = <String, String>{
      'method': 'save_qr_absen',
      'empid': empid,
      'qr_data': qrData,
    };
    if (lon != null) params['lon'] = lon;
    if (lat != null) params['lat'] = lat;
    if (apiLokar != null) params['api_lokar'] = apiLokar;
    final uri =
        Uri.parse('${GlobalData.baseUrlProd}api/absensi/qr_code_updated.jsp')
            .replace(queryParameters: params);
    print('save_qr_absen url: ${uri.toString()}');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return null;
    }
    final dynamic body = json.decode(response.body);
    if (body is! Map) {
      return null;
    }
    return _parseStatusCode(body['status_code']);
  }

  Future<({int? statusCode, bool isQrCode})?> _checkQrAbsen(
      String empid) async {
    if (!globals.isApiLokarRUN) {
      return (statusCode: 200, isQrCode: false);
    }
    final uri =
        Uri.parse('${GlobalData.baseUrlProd}api/absensi/qr_code_updated.jsp')
            .replace(queryParameters: {
      'method': 'check_qr_absen',
      'empid': empid,
    });
    print('check_qr_absen url: ${uri.toString()}');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return null;
    }
    final dynamic body = json.decode(response.body);
    if (body is! Map) {
      return null;
    }
    return (
      statusCode: _parseStatusCode(body['status_code']),
      isQrCode: _parseBool(body['is_qr_code']),
    );
  }

  Future<({int? statusCode, bool hasQrToday, String message})?> _checkQrToday({
    required String empid,
    String? lon,
    String? lat,
    String? apiLokar,
  }) async {
    final params = <String, String>{
      'method': 'check_qr_today',
      'empid': empid,
    };
    if (globals.isApiLokarRUN) {
      if (lon != null) params['lon'] = lon;
      if (lat != null) params['lat'] = lat;
      if (apiLokar != null) params['api_lokar'] = apiLokar;
    }
    final uri = Uri.parse(
            '${GlobalData.baseUrlProd}api/absensi/cek_absens_by_qr_code.jsp')
        .replace(queryParameters: params);
    print('check_qr_today url: ${uri.toString()}');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return null;
    }
    final dynamic body = json.decode(response.body);
    if (body is! Map) {
      return null;
    }
    return (
      statusCode: _parseStatusCode(body['status_code']),
      hasQrToday: _parseBool(body['has_qr_today']),
      message: body['message']?.toString() ?? '',
    );
  }

  int? _parseStatusCode(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  bool _parseBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      return value.toLowerCase() == 'true'; //
    }
    if (value is num) {
      return value != 0;
    }
    return false;
  }

  Future<void> _navigateToAttendanceDriver(
      {bool requireAttendanceQr = true}) async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    if (await VpnGuard.blockIfVpnDetected(context, popOnDismiss: false)) {
      return;
    }
    final bool isOngoing = _isStatusUnitOngoing();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => FrmAttendanceDriver(
          requireAttendanceQr: isOngoing ? false : requireAttendanceQr,
          statusUnit: status_unit,
        ),
      ),
    );
  }

  Future<void> _openKaryawanAttendance() async {
    if (!mounted) return;
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    if (await VpnGuard.blockIfVpnDetected(context, popOnDismiss: false)) {
      return;
    }
    EasyLoading.show(status: 'Cek pengecualian wajah...');
    try {
      final exempt = await AttendanceFaceExceptionService.isExempt();
      if (!mounted) return;
      if (exempt) {
        if (EasyLoading.isShow) EasyLoading.dismiss();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmAttendance()),
        );
        return;
      }
    } catch (e) {
      debugPrint('Pengecualian wajah tidak tersedia: $e');
    }
    EasyLoading.show(status: 'Cek enroll wajah...');
    try {
      final status = await FaceEnrollService.getStatus();
      if (EasyLoading.isShow) EasyLoading.dismiss();
      if (!mounted) return;
      if (status.isApproved) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmAttendance()),
        );
        return;
      }
      if (status.isPending) {
        _showAlert(
          globalScaffoldKey.currentContext ?? context,
          2,
          'Enrollment wajah menunggu approve HRD. Absensi belum bisa dipakai.',
          'Warning',
        );
        return;
      }
      if (status.isRejected) {
        _showAlert(
          globalScaffoldKey.currentContext ?? context,
          0,
          'Enrollment wajah ditolak HRD: ${status.rejectNote.isNotEmpty ? status.rejectNote : 'Silakan enroll ulang.'}',
          'error',
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FrmFaceEnroll()),
        );
        return;
      }
      final cached = await FaceEnrollService.getCachedStatus();
      if (cached != null && cached.isApproved) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmAttendance()),
        );
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const FrmFaceEnroll()),
      );
    } catch (e) {
      if (EasyLoading.isShow) EasyLoading.dismiss();
      if (!mounted) return;
      final cached = await FaceEnrollService.getCachedStatus();
      if (cached != null && cached.isApproved) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmAttendance()),
        );
        return;
      }
      _showAlert(
        globalScaffoldKey.currentContext ?? context,
        0,
        'Koneksi terputus saat cek enroll. Coba lagi.',
        'error',
      );
    }
  }

  Future<void> _goToAttendanceDriverIfSimValid(
      {bool? requireAttendanceQr}) async {
    if (!mounted) return;
    // if (await SimPhoneGuard.blockIfPhoneInvalid(context)) {
    //   return;
    // }
    // QR absensi (driver mixer & non-mixer) divalidasi langsung di FrmAttendanceDriver (menggunakan QR ANP)
    final needQr = requireAttendanceQr ?? false;
    await _navigateToAttendanceDriver(requireAttendanceQr: needQr);
  }

  /// Scan QR + POST Logkar /transporter/sync/tm (wajib sukses).
  /// Dipakai setiap submit INLOADING.
  Future<bool> _scanAndCheckInMotiveTm(
      {String loadingStatus = 'Scan QR Motive TM...'}) async {
    sharedPreferences ??= await SharedPreferences.getInstance();
    final String? qrData = await openQrScanner(context);
    if (!mounted) return false;
    if (qrData == null || qrData.trim().isEmpty) {
      alert(globalScaffoldKey.currentContext!, 0,
          'Scan QR Motive TM wajib dilakukan', 'error');
      return false;
    }

    EasyLoading.show(status: loadingStatus);
    try {
      final gpsResult = await GpsSecurityChecker.checkGpsSecurity();
      final lat = (gpsResult['latitude'] ?? 0).toString();
      final lon = (gpsResult['longitude'] ?? 0).toString();
      final phone = sharedPreferences!.getString('phone') ?? '';
      final result = await LogkarApiService.checkInMotiveTm(
        driverPhone: phone,
        qrData: qrData.trim(),
        latitude: lat,
        longitude: lon,
      );
      if (!mounted) return false;
      EasyLoading.dismiss();
      if (!result.ok) {
        alert(
          globalScaffoldKey.currentContext!,
          0,
          result.message.isNotEmpty
              ? result.message
              : 'Gagal check-in Motive TM',
          'error',
        );
        return false;
      }
      return true;
    } catch (e) {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      alert(globalScaffoldKey.currentContext!, 0,
          'Gagal check-in Motive TM: $e', 'error');
      return false;
    }
  }

  Future scanQRCode() async {
    // TODO: Integrate mobile_scanner - qrscan deprecated
    String? cameraScanResult = null;
    setState(() {
      scanResult = cameraScanResult ?? '';
      if (scanResult.isNotEmpty) {
        showDialog(
          context: context,
          builder: (context) => new AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: new Text('Information'),
            content: new Text(
                "ITEM ID ${scanResult}, proses lanjut, untuk penginputan?"),
            actions: <Widget>[
              new ElevatedButton.icon(
                icon: Icon(Icons.camera_alt, color: Colors.white, size: 24.0),
                label: Text("Ok"),
                onPressed: () async {
                  print('Clicked');
                },
                style: ElevatedButton.styleFrom(
                    elevation: 0.0,
                    backgroundColor: Colors.grey,
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    textStyle:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    });
  }

  Future getDataPreference() async {
    sharedPreferences = await SharedPreferences.getInstance();
    setState(() {
      sharedPreferences!.setString("lat_lon", "");
      username = sharedPreferences!.getString("username") ?? '';
      loginname = sharedPreferences!.getString("loginname") ?? '';
      final bool isDriverUser = loginname.trim().toUpperCase() == "DRIVER";
      isMenuForeman = isDriverUser
          ? false
          : (sharedPreferences!.getString("isMenuForeman") == "1");
      globals.akses_pages = isDriverUser
          ? []
          : (sharedPreferences!.getStringList("akses_pages") ?? []);
      print(globals.akses_pages);
      statusKaryawanInfo =
          sharedPreferences!.getString("status_karyawan") ?? '';
      login_type = sharedPreferences!.getString("login_type") ?? ''; //

      ismixer = sharedPreferences!.getString("ismixer") ?? 'false';

      vhcid = sharedPreferences!.getString("vhcid") ?? '';
      vhckm = sharedPreferences!.getString("vhckm") ?? '';
      vhcnopol = sharedPreferences!.getString("vhcnopol") ?? '';
      locid = sharedPreferences!.getString("locid") ?? '';
      print("loginname ${loginname}");
      print("statusKaryawanInfo ${statusKaryawanInfo}");
      print(locid);
      firstName = sharedPreferences!.getString("name") ?? '';
      cpyid = sharedPreferences!.getString("cpyid") ?? '';
      cpyname = sharedPreferences!.getString("cpyname") ?? '';
      sharedPreferences!.setString("page", "dashboard");

      if (loginname != null && loginname != "") {
        if (loginname == "DRIVER") {
          cekDetailInfo("status_unit");
          cekDetailInfo("sim");
          cekDetailInfo("stnk");
          cekDetailInfo("kir");
          fetchPoints();
          _fetchDriverRating();
        }
        if (loginname == "MECHANIC") {
          print('status_mc_out_standing ${loginname}');
          cekDetailInfoMECHANIC("status_mc_out_standing");
        }

        _setupBannerItems();
      }
      _fetchUserPhoto();
    });
    _setupMenuItems();
    _fetchRunningInfo();
    await _refreshAduanRoleUsers();
    _startAduanNotifPoller();
    if (mounted) {
      cekIsActiveUser();
      _startSessionActivePoller();
      // Sinkronkan durasi idle dari API + baseline sentuhan setelah prefs dashboard siap.
      UserInactivityController.resetTimer();
      UserInactivityController.reloadIdleDuration();
    }
  }

  void _startSessionActivePoller() {
    _sessionActiveTimer?.cancel();
    _sessionActiveTimer = Timer.periodic(
      const Duration(seconds: _sessionCheckIntervalSeconds),
      (_) => cekIsActiveUser(),
    );
  }

  Future<void> _logoutInactiveSession() async {
    if (_sessionLogoutInProgress) {
      return;
    }
    // Mixer sedang kirim posisi Logkar: jangan logout otomatis (prefs.clear akan matikan service).
    if (await LogkarPositionBackgroundService.shouldBlockAutoLogout()) {
      print(
          'cekIsActiveUser: skip auto logout (Logkar mixer position tracking aktif)');
      return;
    }
    _sessionLogoutInProgress = true;
    _sessionActiveTimer?.cancel();
    NotificationService().stopPolling();
    try {
      final prefs = await SharedPreferences.getInstance();
      await DmsSession.logout(prefs);
    } catch (e) {
      print(e);
    }
    try {
      final nav = appNavigatorKey.currentState;
      if (nav != null) {
        nav.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } finally {
      _sessionLogoutInProgress = false;
    }
  }

  String _menuOrderPrefKey() =>
      'dashboard_menu_order_${username.trim().toUpperCase()}';

  bool _shouldSplitMenus() {
    // Jika menu lebih dari 2 baris (lebih dari 8 menu), pisahkan ke tombol More
    return _anpServiceList.length > 8;
  }

  void _applySavedMenuOrder() {
    final saved = sharedPreferences?.getStringList(_menuOrderPrefKey());
    if (saved == null || saved.isEmpty) {
      return;
    }

    final orderMap = <int, int>{};
    for (var i = 0; i < saved.length; i++) {
      final id = int.tryParse(saved[i]);
      if (id != null) {
        orderMap[id] = i;
      }
    }
    if (orderMap.isEmpty) {
      return;
    }

    final known = <AnpService>[];
    final unknown = <AnpService>[];
    for (final item in _anpServiceList) {
      final id = item.idKey;
      if (id != null && orderMap.containsKey(id)) {
        known.add(item);
      } else {
        unknown.add(item);
      }
    }
    known.sort((a, b) => orderMap[a.idKey!]!.compareTo(orderMap[b.idKey!]!));
    _anpServiceList = [...known, ...unknown];
  }

  Future<void> _saveMenuOrder(List<AnpService> ordered) async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    final ids = ordered
        .where((e) => e.idKey != null && e.idKey != 999)
        .map((e) => e.idKey.toString())
        .toList();
    await prefs.setStringList(_menuOrderPrefKey(), ids);
    sharedPreferences = prefs;
    if (!mounted) {
      return;
    }
    setState(() {
      _anpServiceList = List<AnpService>.from(ordered);
      _organizeMenus();
    });
  }

  Future<void> _resetMenuOrder() async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    await prefs.remove(_menuOrderPrefKey());
    if (!mounted) {
      return;
    }
    _setupMenuItems();
  }

  void _setupMenuItems() {
    _fetchMenusFromApi();
  }

  IconData _resolveMenuIcon(String? iconName) {
    if (iconName == null || iconName.isEmpty) return Icons.widgets_outlined;
    final name = iconName.trim().toLowerCase();
    switch (name) {
      case 'bubble_chart':
        return Icons.bubble_chart;
      case 'drive_eta_rounded':
        return Icons.drive_eta_rounded;
      case 'electric_car_outlined':
        return Icons.electric_car_outlined;
      case 'bar_chart':
        return Icons.bar_chart;
      case 'alarm_on':
        return Icons.alarm_on;
      case 'queue':
        return Icons.queue;
      case 'work_outlined':
        return Icons.work_outlined;
      case 'car_repair':
        return Icons.car_repair;
      case 'home_repair_service_outlined':
        return Icons.home_repair_service_outlined;
      case 'fact_check_outlined':
        return Icons.fact_check_outlined;
      case 'donut_large':
        return Icons.donut_large;
      case 'today_outlined':
        return Icons.today_outlined;
      case 'fingerprint':
        return Icons.fingerprint;
      case 'fingerprint_rounded':
        return Icons.fingerprint_rounded;
      case 'inventory':
        return Icons.inventory;
      case 'web_asset':
        return Icons.web_asset;
      case 'room_preferences':
        return Icons.room_preferences;
      case 'approval':
        return Icons.approval;
      case 'credit_card':
        return Icons.credit_card;
      case 'handyman':
        return Icons.handyman;
      case 'add_location_alt_outlined':
        return Icons.add_location_alt_outlined;
      case 'point_of_sale':
        return Icons.point_of_sale;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'person_outline':
        return Icons.person_outline;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'face_retouching_natural':
        return Icons.face_retouching_natural;
      case 'qr_code_scanner':
        return Icons.qr_code_scanner;
      case 'delicious':
        return FontAwesomeIcons.delicious;
      case 'storage':
        return Icons.storage;
      case 'support_agent':
        return Icons.support_agent;
      case 'map_outlined':
        return Icons.map_outlined;
      case 'play_arrow':
        return Icons.play_arrow;
      case 'add_chart':
        return Icons.add_chart;
      case 'closed_caption':
        return Icons.closed_caption;
      case 'location_on':
        return Icons.location_on;
      case 'verified_user_outlined':
      case 'verified_user':
        return Icons.verified_user_outlined;
      case 'health_and_safety':
      case 'health_and_safety_outlined':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.widgets_outlined;
    }
  }

  Color _resolveMenuColor(String? colorHex, Color fallback) {
    if (colorHex == null || colorHex.isEmpty) return fallback;
    try {
      String hex = colorHex.replaceAll('#', '').trim();
      if (hex.length == 6) hex = 'FF' + hex;
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  } //

  Future<void> _fetchMenusFromApi() async {
    if (_menuRequestInFlight || !mounted) return;
    _menuRetryTimer?.cancel();
    _menuRequestInFlight = true;
    // Menu yang terlihat harus berasal dari konfigurasi aktif di server.
    // Cache lama dapat menampilkan menu yang sudah dinonaktifkan di web.
    try {
      final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final currentUsername =
          username.isNotEmpty ? username : (prefs.getString('username') ?? '');
      final currentLoginname = loginname.isNotEmpty
          ? loginname
          : (prefs.getString('loginname') ?? '');
      if (currentUsername.isEmpty) {
        throw StateError('Username belum tersedia saat memuat menu');
      }
      final bool isDriverUser = (currentLoginname.trim().toUpperCase() == "DRIVER" ||
          (loginname ?? '').trim().toUpperCase() == "DRIVER");
      final rolesList = isDriverUser
          ? <String>[]
          : (globals.akses_pages ?? prefs.getStringList("akses_pages") ?? []);
      final roles = rolesList.join(',');
      final bool effectiveForeman = !isDriverUser && isMenuForeman;
      final url = Uri.parse(
        "${GlobalData.baseUrl}api/menu/api_menu_dashboard.jsp?method=list-user-menus"
        "&username=${Uri.encodeComponent(currentUsername)}"
        "&loginname=${Uri.encodeComponent(currentLoginname)}"
        "&roles=${Uri.encodeComponent(roles)}"
        "&ismixer=${ismixer == 'true' ? 'true' : 'false'}"
        "&isforeman=${effectiveForeman ? 'true' : 'false'}",
      );
      final response = await http.get(url).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw StateError('HTTP ${response.statusCode} saat memuat menu');
      }
      final res = jsonDecode(response.body);
      if (res['status_code'] == '200' && res['data'] is List) {
          if (res['dashboard_theme'] != null) {
            final theme =
                res['dashboard_theme'].toString().trim().toLowerCase();
            if (theme != _dashboardTheme) {
              if (mounted) {
                setState(() {
                  _dashboardTheme = theme;
                });
              } else {
                _dashboardTheme = theme;
              }
            }
          }
          final List dynamicList = res['data'];
          _applyDynamicMenuList(dynamicList, fromServer: true);
          _menuRetryAttempt = 0;
      } else {
        throw StateError('Respons menu dari server tidak valid');
      }
    } catch (e) {
      debugPrint("Error fetching dynamic menus from API: $e");
      if (mounted && !_menuLoaded) {
        setState(() => _menuRequestFailed = true);
        final delay = [2, 4, 8, 15, 30][
            _menuRetryAttempt < 4 ? _menuRetryAttempt : 4];
        _menuRetryAttempt++;
        _menuRetryTimer = Timer(Duration(seconds: delay), () {
          if (mounted) _fetchMenusFromApi();
        });
      }
    } finally {
      _menuRequestInFlight = false;
    }
  }

  void _applyDynamicMenuList(List dynamicList, {bool fromServer = false}) {
    final List<AnpService> fetchedServices = [];
    for (var item in dynamicList) {
      final int idKey = int.tryParse(item['id_key']?.toString() ?? '0') ?? 0;
      final String title = item['title']?.toString() ?? '';
      final String iconName = item['icon']?.toString() ?? '';
      final String colorHex = item['color']?.toString() ?? '#FF6600';
      final String roleAccess = item['role_access']?.toString() ?? '';
      final String badgeNewStr = item['badge_new_since']?.toString() ?? '';
      DateTime? badgeNewDate = DateTime.tryParse(badgeNewStr);
      if (badgeNewDate == null && idKey == 40) {
        badgeNewDate = DateTime(2026, 6, 3);
      }

      if (idKey > 0 && title.isNotEmpty) {
        fetchedServices.add(AnpService(
          image: _resolveMenuIcon(iconName),
          color: _resolveMenuColor(colorHex, primaryOrange),
          idKey: idKey,
          title: title,
          badgeNewSince: badgeNewDate,
          roleAccess: roleAccess,
          fromServerMenu: fromServer,
        ));
      }
    }
    if (mounted) {
      setState(() {
        _anpServiceList = List<AnpService>.from(fetchedServices);
        _menuLoaded = true;
        _menuRequestFailed = false;
        _applySavedMenuOrder();
        _organizeMenus();
      });
    }
  }

  // ✅ ADDED: Function untuk memisahkan menu utama dan tambahan
  void _organizeMenus() {
    _additionalMenuList.clear();

    if (_shouldSplitMenus()) {
      // Jika ADMIN/OP/DRIVER dan menu lebih dari 7, pisahkan (7 menu + 1 "More" = 8 / 2 baris grid)
      _mainMenuList = _anpServiceList.take(MAX_MAIN_MENU).toList();
      _additionalMenuList = _anpServiceList.skip(MAX_MAIN_MENU).toList();

      // Tambahkan menu "More"
      _mainMenuList.add(const AnpService(
          image: Icons.more_horiz,
          color: Colors.grey,
          idKey: 999, // Special ID untuk More
          title: "More"));
    } else {
      // PENTING: Gunakan List.from agar _mainMenuList BUKAN referensi yang sama dengan _anpServiceList!
      _mainMenuList = List<AnpService>.from(_anpServiceList);
    }
  }

  void _showMenuCustomizer() {
    if (_anpServiceList.length < 2) {
      return;
    }

    final editable = List<AnpService>.from(_anpServiceList);
    final splitMenus = _shouldSplitMenus();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    Container(
                      padding: EdgeInsets.fromLTRB(16, 16, 8, 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryOrange, darkOrange],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.reorder, color: Colors.white),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Atur Menu',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await _resetMenuOrder();
                                  if (sheetContext.mounted) {
                                    Navigator.pop(sheetContext);
                                  }
                                  if (mounted) {
                                    ScaffoldMessenger.of(this.context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Urutan menu direset ke default'),
                                      ),
                                    );
                                  }
                                },
                                child: Text(
                                  'Reset',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close, color: Colors.white),
                                onPressed: () => Navigator.pop(sheetContext),
                              ),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(
                              splitMenus
                                  ? 'Drag untuk ubah urutan. $MAX_MAIN_MENU menu pertama tampil di Menu Utama.'
                                  : 'Drag untuk ubah urutan menu.',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ReorderableListView.builder(
                        scrollController: scrollController,
                        padding: EdgeInsets.symmetric(vertical: 8),
                        itemCount: editable.length,
                        onReorder: (oldIndex, newIndex) {
                          setModalState(() {
                            if (newIndex > oldIndex) {
                              newIndex -= 1;
                            }
                            final item = editable.removeAt(oldIndex);
                            editable.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final service = editable[index];
                          final isMainSlot =
                              splitMenus && index < MAX_MAIN_MENU;
                          return Card(
                            key: ValueKey('menu_${service.idKey}'),
                            margin: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (service.color ?? Colors.grey)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  service.image,
                                  color: service.color,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                service.title ?? '',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: splitMenus
                                  ? Text(
                                      isMainSlot
                                          ? 'Menu Utama'
                                          : 'Menu Tambahan',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isMainSlot
                                            ? darkOrange
                                            : Colors.grey.shade600,
                                      ),
                                    )
                                  : null,
                              trailing: ReorderableDragStartListener(
                                index: index,
                                child: Icon(
                                  Icons.drag_handle,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryOrange,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () async {
                              await _saveMenuOrder(editable);
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                              if (mounted) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text('Urutan menu disimpan'),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              'Simpan',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _setupBannerItems() {
    _bannerList.add(
        new BannerBottom(title: "Banner 1", image: "assets/img/banner1.jpg"));
    _bannerList.add(
        new BannerBottom(title: "Banner 2", image: "assets/img/banner2.jpg"));
    _bannerList.add(
        new BannerBottom(title: "Banner 3", image: "assets/img/banner3.jpg"));
    _bannerList.add(
        new BannerBottom(title: "Banner 1", image: "assets/img/banner1.jpg"));
    _bannerList.add(
        new BannerBottom(title: "Banner 2", image: "assets/img/banner2.jpg"));
  }

  Future<String> GetVhcidDo() async {
    try {
      final JsonDecoder _decoder = new JsonDecoder();
      sharedPreferences = await SharedPreferences.getInstance();
      String drvid = sharedPreferences!.getString("drvid") ?? '';
      var resVhcid = "";
      var vDo = sharedPreferences!.getString("vhcidfromdo") ?? '';
      if (vDo == null || vDo == "") {
        var urlData =
            "${GlobalData.baseUrlProd}api/log_receive_do.jsp?method=vehicle-log&drvid=" +
                drvid;
        Uri myUri = Uri.parse(urlData);
        print(myUri.toString());
        var response =
            await http.get(myUri, headers: {"Accept": "application/json"});
        setState(() {
          if (response.statusCode == 200) {
            var result = json.decode(response.body)[0];
            print(result['vhcid']);
            resVhcid = result['vhcid']?.toString() ?? '';
            sharedPreferences!.setString("vhcidfromdo", resVhcid);
          }
        });
      }
      return resVhcid;
    } catch (e) {
      print(e);
      return '';
    }
  }

  Future GetCountStoring() async {
    try {
      var urlData =
          "${GlobalData.baseUrlProd}api/list_storing.jsp?method=count-data-storing";
      Uri myUri = Uri.parse(urlData);
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        var result = json.decode(response.body);
        if (mounted) {
          setState(() {
            countNotif = result['total'] == null
                ? 0
                : int.tryParse(result['total'].toString()) ?? 0;
          });
        }
      }
    } catch (e) {
      print("GetCountStoring error: $e");
    }
  }

  Future GetAbsensiSummary() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String imeiid = prefs.getString("androidID") ?? '';
      var urlData =
          "${GlobalData.baseUrlProd}api/absensi/list_total_absensi.jsp?method=list_absensi&imeiid=${imeiid}";
      var encoded = Uri.encodeFull(urlData);
      Uri myUris = Uri.parse(encoded);
      var responses =
          await http.get(myUris, headers: {"Accept": "application/json"});
      print(responses);
      if (responses.statusCode == 200) {
        var result = json.decode(responses.body);
        setState(() {
          hadir = result['hadir'] == null ? "0" : result['hadir'];
          sakit = result['sakit'] == null ? "0" : result['sakit'];
          izin = result['izin'] == null ? "0" : result['izin'];
          cuti = result['cuti'] == null ? "0" : result['cuti'];
          storing = result['storing'] == null ? "0" : result['storing'];
          print('Hadir');
        });
      }
    } catch (e) {
      print('Error');
      print(e);
    }
  }

  Future<String> cekDetailInfoMECHANIC(String method) async {
    try {
      final JsonDecoder _decoder = new JsonDecoder();
      sharedPreferences = await SharedPreferences.getInstance();
      String vhcid = sharedPreferences!.getString("vhcid") ?? '';
      String drvid = sharedPreferences!.getString("drvid") ?? '';
      String mechanicid = sharedPreferences!.getString("mechanicid") ?? '';

      print('mechanicid ${mechanicid}');
      var urlData = "";
      if (method == "status_mc_out_standing") {
        urlData =
            "${GlobalData.baseUrlProd}api/detail_info.jsp?method=status_mc_out_standing&mcid=" +
                mechanicid;
        print(urlData);
      }
      Uri myUri = Uri.parse(urlData);
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      setState(() {
        var result = _decoder.convert(response.body);
        print(result);
        if (result['status_code'] == '200') {
          print('status code ${result['status_code']}');
          if (method == "status_mc_out_standing") {
            data.add({
              "name": "status_unit",
              "from": "",
              "to": "",
              "status": result['status'],
              "nopol": result['nopol'],
            });
          } else {
            var from = result['from'] == null ? '' : result['from'];
            var to = result['to'] == null ? '' : result['to'];
            data.add({
              "name": method,
              "from": from,
              "to": to,
              "status": "",
              "nopol": ""
            });
          }
          print("data ${data}");
        }
      });
    } catch (e) {
      print(e);
    }
    return "Successfull";
  }

  Future<String> cekDetailInfo(String method) async {
    try {
      final JsonDecoder _decoder = new JsonDecoder();
      sharedPreferences = await SharedPreferences.getInstance();
      String vhcid = sharedPreferences!.getString("vhcid") ?? '';
      String drvid = sharedPreferences!.getString("drvid") ?? '';
      var urlData = "";
      if (method == "status_unit") {
        urlData =
            "${GlobalData.baseUrlProd}api/detail_info.jsp?method=status_unit_new&vhcid=" +
                vhcid +
                "&drvid=" +
                drvid;
        print(urlData);
      } else if (method == "sim") {
        urlData =
            "${GlobalData.baseUrlProd}api/detail_info.jsp?method=sim&drvid=" +
                drvid +
                "&drvid=" +
                drvid;
      } else if (method == "stnk") {
        urlData =
            "${GlobalData.baseUrlProd}api/detail_info.jsp?method=stnk&vhcid=" +
                vhcid +
                "&drvid=" +
                drvid;
      } else if (method == "kir") {
        urlData =
            "${GlobalData.baseUrlProd}api/detail_info.jsp?method=kir&vhcid=" +
                vhcid +
                "&drvid=" +
                drvid;
      }
      Uri myUri = Uri.parse(urlData);
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      setState(() {
        var result = _decoder.convert(response.body);
        print(result);
        if (result['status_code'] == '200') {
          if (method == "status_unit") {
            data.add({
              "name": "status_unit",
              "from": "",
              "to": "",
              "status": result['status'],
              "nopol": result['nopol'],
            });
          } else {
            var from = result['from'] == null ? '' : result['from'];
            var to = result['to'] == null ? '' : result['to'];
            data.add({
              "name": method,
              "from": from,
              "to": to,
              "status": "",
              "nopol": ""
            });
          }
        }
      });
    } catch (e) {
      print(e);
    }
    return "Successfull";
  }

  Future<String> cekIsActiveUser() async {
    try {
      sharedPreferences = await SharedPreferences.getInstance();
      final user = username.trim().isNotEmpty
          ? username
          : (sharedPreferences!.getString('username') ?? '');
      if (user.isEmpty) {
        return 'Successfull';
      }

      Uri myUri = Uri.parse(
          '${GlobalData.baseUrlProd}api/is_sign.jsp?method=is_sign&username=$user');
      print(myUri.toString());
      final response =
          await http.get(myUri, headers: {'Accept': 'application/json'});
      if (!mounted) {
        return 'Successfull';
      }
      final JsonDecoder _decoder = JsonDecoder();
      final result = _decoder.convert(response.body);
      if (result is! Map) {
        return 'Successfull';
      }
      if (result['status_code']?.toString() != '200') {
        return 'Successfull';
      }
      final rawActive = result['is_active'];
      if (rawActive == null) {
        return 'Successfull';
      }
      final active = rawActive.toString().toLowerCase();
      if (active != 'act' && active != 'active') {
        await _logoutInactiveSession();
      } else {
        print(result['is_active']);
      }
    } catch (e) {
      print(e);
    }
    return 'Successfull';
  }

  Future<void> saveDriverTokenToFirebase(String tokens) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final String method = 'driver-token';
    final String vhcid = prefs.getString('vhcid') ?? '';
    final String drvid = prefs.getString('drvid') ?? '';
    final String token = tokens;

    final Uri url = Uri.parse(
            'https://apps.tuluatas.com/trucking/mobile/api/firebase/save_token.jsp')
        .replace(
      queryParameters: {
        'method': method,
        'drvid': drvid,
        'vhcid': vhcid,
        'token': token
      },
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('Response: $responseData');
        if (responseData['success'] == true) {
          print('Token berhasil diperbarui: ${responseData['message']}');
        } else {
          print('Gagal: ${responseData['message']}');
        }
      } else {
        print('Error: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('Terjadi error: $e');
    }
  }

  void _setupNotifications() {
    print('ðŸ” DEBUG: Setting up notifications in ViewDashboard...');
    _notificationSubscription?.cancel();
    _dialogDebounceTimer?.cancel();
    _notificationService.resetService();

    _notificationSubscription = _notificationService.notificationStream.listen(
      (notifications) {
        print(
            'ðŸ” DEBUG: Stream received ${notifications.length} notifications');
        setState(() {
          _notifications = notifications;
        });
        if (notifications.isNotEmpty && !_isDialogShowing) {
          _dialogDebounceTimer?.cancel();
          _dialogDebounceTimer = Timer(Duration(milliseconds: 500), () {
            _showLatestNotification(notifications);
          });
        }
      },
      onError: (error) {
        print('âŒ ERROR: Stream error: $error');
      },
      onDone: () {
        print('ðŸ” DEBUG: Stream done');
      },
    );

    _notificationService.startNotificationTimer(intervalSeconds: 30);
    print('ðŸ” DEBUG: Notification setup completed');
  }

  void _showLatestNotification(List<NotificationData> notifications) {
    if (!mounted || context == null || _isDialogShowing) return;

    NotificationData? newNotification;
    for (var notification in notifications) {
      if (!_shownNotificationIds.contains(notification.id)) {
        newNotification = notification;
        break;
      }
    }

    if (newNotification != null) {
      print('ðŸ” DEBUG: Showing new notification: ${newNotification.id}');
      _shownNotificationIds.add(newNotification.id);
      _showNotificationDialog(newNotification);
    }
  }

  void _showNotificationDialog(NotificationData notification) {
    print(
        'ðŸ” DEBUG: Attempting to show notification dialog for ID: ${notification.id}');

    if (_isDialogShowing) {
      print('âš ï¸ WARNING: Dialog already showing, skipping...');
      return;
    }

    if (!mounted || context == null) {
      print('âŒ ERROR: Context not available for dialog');
      return;
    }

    _isDialogShowing = true;

    try {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.assignment, color: primaryOrange, size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'P2H Notification',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.p2hnumber ?? 'P2H Number',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 8),
                      Text(
                        notification.note_verifikasi ?? 'Tidak ada catatan',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      'Driver: ${notification.drvid}',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _isDialogShowing = false;
                },
                child: Text('Tutup'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _isDialogShowing = false;
                  _handleNotificationTap(notification);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryOrange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Tandai Dibaca'),
              ),
            ],
          );
        },
      ).then((_) {
        _isDialogShowing = false;
      });

      print('âœ… SUCCESS: Dialog shown successfully');
    } catch (e) {
      print('âŒ ERROR: Failed to show dialog: $e');
      _isDialogShowing = false;
    }
  }

  void _handleNotificationTap(NotificationData notification) async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    print('ðŸ” DEBUG: Handling notification tap for: ${notification.id}');
    try {
      await _notificationService.sendNotificationResponse(notification);
      _notificationService.removeNotification(notification.id);
      print('âœ… SUCCESS: Notification handled successfully');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notifikasi telah ditandai sebagai dibaca'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      print('âŒ ERROR: Exception in _handleNotificationTap: $e');
    }
  }

  String? _customBgUrl;

  Future<void> _loadSavedBackground() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? cached = prefs.getString('bg_mobile_url');
      if (cached != null && cached.isNotEmpty && mounted) {
        setState(() {
          _customBgUrl = cached;
        });
      }
      final url =
          '${GlobalData.baseUrl}api/menu/api_bg_mobile.jsp?method=get-active-bg';
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status_code'] == '200' && data['data'] != null) {
          String urlPic = data['data']['url_picture'] ?? '';
          if (urlPic.isNotEmpty) {
            String fullUrl = urlPic.startsWith('http')
                ? urlPic
                : '${GlobalData.baseUrlOri}$urlPic';
            await prefs.setString('bg_mobile_url', fullUrl);
            if (mounted && fullUrl != _customBgUrl) {
              setState(() {
                _customBgUrl = fullUrl;
              });
            }
          }
        }
      }
    } catch (e) {
      print('Error load bg dashboard: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _shineAnimation = Tween<double>(begin: -0.75, end: 1.25).animate(
      CurvedAnimation(
        parent: _shineController,
        curve: Curves.linear,
      ),
    );
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }

    getDataPreference();
    GetAbsensiSummary();
    GetCountStoring();
    initUniqueIdentifierState();
    _checkBiometric();
    _getAvailableBiometric();
    GetListDo();
    _loadSavedBackground();
    //print('widget_isMenuForeman ${widget.widget_isMenuForeman}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final account = widget.deviceSyncUsername;
        if (account != null) unawaited(_syncDeviceAfterLogin(account));
        AppUpdateHelper.checkAndPromptUpdate(context);
      }
    });
    Future.delayed(Duration(milliseconds: 1000), () {
      if (mounted) {
        _setupNotifications();
      }
    });

    timer = Timer.periodic(Duration(seconds: 5), (Timer t) {
      GetCountStoring();
      if (login_type == "MIXER" || loginname == 'DRIVER') {
        GetListDo();
      }
    });
  }

  @override
  void dispose() {
    print('ðŸ” DEBUG: ViewDashboard dispose called');
    _notificationSubscription?.cancel();
    timer?.cancel();
    _menuRetryTimer?.cancel();
    _runningTextTimer?.cancel();
    _runningTextScrollController.dispose();
    _shineController.dispose();
    _dialogDebounceTimer?.cancel();
    _isDialogShowing = false;
    _shownNotificationIds.clear();
    _notificationService.dispose();
    _aduanNotifTimer?.cancel();
    _sessionActiveTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchPoints() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var driverId = prefs.getString('drvid') ?? '';
    final url = Uri.parse(
        '${GlobalData.baseUrl}api/list_point_driver.jsp?method=get-points&drvid=${driverId}');
    print('Points driver ${url}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status_code'] == "200") {
          setState(() {
            points = data['jumlah'];
          });
        }
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> _fetchDriverRating() async {
    try {
      final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final drvid = (prefs.getString('drvid') ?? '').trim();
      if (drvid.isEmpty) {
        return;
      }
      final url = Uri.parse(
          '${GlobalData.baseUrl}api/driver/get_driver_rate.jsp?drvid=${Uri.encodeComponent(drvid)}');
      debugPrint('Fetching driver rating: $url');
      final response = await http.get(url, headers: {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        if (data is Map &&
            (data['status_code'] == 200 || data['status_code'] == '200')) {
          if (mounted) {
            setState(() {
              _driverAvgRate = (data['avg_rate'] is num)
                  ? (data['avg_rate'] as num).toDouble()
                  : double.tryParse(data['avg_rate']?.toString() ?? '0') ?? 0.0;
              _driverStarCount = (data['star_count'] is num)
                  ? (data['star_count'] as num).toInt()
                  : int.tryParse(data['star_count']?.toString() ?? '0') ?? 0;
              _driverTotalRate = (data['total_rate'] is num)
                  ? (data['total_rate'] as num).toInt()
                  : int.tryParse(data['total_rate']?.toString() ?? '0') ?? 0;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error _fetchDriverRating: $e');
    }
  }

  Future<void> fetchPointsList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var driverId = prefs.getString('drvid') ?? '';
    final url = Uri.parse(
        '${GlobalData.baseUrl}api/list_point_driver.jsp?method=get-list-points&drvid=${driverId}');
    print('Points driver ${url}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        setState(() {
          pointDetails = data;
        });
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> _fetchRunningInfo() async {
    if (!_isRunningInfoAllowedRole()) {
      _runningTextTimer?.cancel();
      if (mounted) {
        setState(() {
          _isLoadingRunningInfo = false;
          _runningInfoItems = [];
        });
      }
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoadingRunningInfo = true;
    });

    try {
      final response = await http.get(Uri.parse(_informasiApiUrl));
      if (response.statusCode != 200) {
        throw Exception(
            'Gagal mengambil data informasi (${response.statusCode})');
      }

      final decoded = json.decode(response.body);
      if (decoded is! List) {
        throw Exception('Format response informasi tidak sesuai');
      }

      final filteredType = _runningInfoTypeForRole();
      final items = decoded
          .whereType<Map>()
          .where((e) {
            final itemType =
                (e['intype'] ?? '').toString().trim().toUpperCase();
            if (filteredType == 'ALL') return true;
            return itemType == filteredType ||
                itemType == 'ALL' ||
                itemType.isEmpty;
          })
          .map((e) => (e['teks_informasi'] ?? '').toString().trim())
          .where((text) => text.isNotEmpty)
          .toList();

      if (!mounted) return;

      setState(() {
        _runningInfoItems = items;
        _isLoadingRunningInfo = false;
      });

      _startRunningText();
    } catch (e) {
      print('Failed to fetch running info: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingRunningInfo = false;
        _runningInfoItems = [];
      });
    }
  }

  void _startRunningText() {
    _runningTextTimer?.cancel();

    if (_runningInfoItems.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_runningTextScrollController.hasClients) return;

      final maxExtent = _runningTextScrollController.position.maxScrollExtent;
      if (maxExtent <= 0) return;

      _runningTextTimer =
          Timer.periodic(const Duration(milliseconds: 35), (timer) {
        if (!mounted || !_runningTextScrollController.hasClients) {
          timer.cancel();
          return;
        }

        final currentOffset = _runningTextScrollController.offset;
        final maxOffset = _runningTextScrollController.position.maxScrollExtent;
        final nextOffset = currentOffset + 1.1;

        if (nextOffset >= maxOffset) {
          _runningTextScrollController.jumpTo(0);
          return;
        }

        _runningTextScrollController.jumpTo(nextOffset);
      });
    });
  }

  String _buildRunningInfoText() {
    if (_runningInfoItems.isEmpty) return 'Tidak ada informasi terbaru';

    final baseText = _runningInfoItems.join('     â€¢     ');
    return '$baseText     â€¢     $baseText';
  }

  void _showRunningInfoDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.campaign, color: Color(0xFFFF6A00)),
              SizedBox(width: 8),
              Text('Informasi Terbaru'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: _runningInfoItems.isEmpty
                ? Text(
                    'Tidak ada informasi untuk ditampilkan.',
                    style: TextStyle(fontSize: 14),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _runningInfoItems.length,
                    separatorBuilder: (_, __) => Divider(height: 14),
                    itemBuilder: (context, index) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Icon(
                              Icons.circle,
                              size: 8,
                              color: Color(0xFFFF8A00),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _runningInfoItems[index],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRunningInfoBanner() {
    if (!_isRunningInfoAllowedRole()) {
      return SizedBox.shrink();
    }

    if (_runningInfoItems.isNotEmpty &&
        (_runningTextTimer == null || !_runningTextTimer!.isActive)) {
      _startRunningText();
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: _showRunningInfoDialog,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6A00), Color(0xFFFFA726)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Color(0x66FF7A18),
                blurRadius: 15,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Icon(Icons.campaign, color: Colors.white, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: _isLoadingRunningInfo
                        ? Text(
                            'Memuat informasi...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : ClipRect(
                            child: SingleChildScrollView(
                              controller: _runningTextScrollController,
                              scrollDirection: Axis.horizontal,
                              physics: NeverScrollableScrollPhysics(),
                              child: Text(
                                _buildRunningInfoText(),
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.visible,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: _fetchRunningInfo,
                    child: Icon(Icons.refresh, size: 18, color: Colors.white),
                  ),
                ],
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _shineAnimation,
                    builder: (context, child) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              Positioned(
                                top: 0,
                                bottom: 0,
                                left: constraints.maxWidth *
                                    _shineAnimation.value,
                                width: constraints.maxWidth * 0.5,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.skewX(-0.45),
                                  child: Container(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar({
    double size = 50,
    double radius = 25,
    IconData fallbackIcon = Icons.person,
  }) {
    final String photoUrl = _userPhotoUrl.trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(fallbackIcon,
                        color: Colors.white, size: size * 0.56),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: size * 0.42,
                      height: size * 0.42,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              )
            : Center(
                child: Icon(fallbackIcon,
                    color: Colors.white, size: size * 0.56),
              ),
      ),
    );
  }

  Future<void> _fetchUserPhoto() async {
    try {
      final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
      final statusKaryawan =
          (prefs.getString('status_karyawan') ?? '').trim().toUpperCase();
      final currentLoginName =
          (prefs.getString('loginname') ?? '').trim().toUpperCase();
      final isDriver =
          statusKaryawan == 'DRIVER' || currentLoginName == 'DRIVER';

      if (isDriver) {
        final drvid = (prefs.getString('drvid') ?? '').trim();
        String photoDriver = (prefs.getString('photo_driver') ?? '').trim();

        // 1. Tampilkan dari SharedPreferences jika sudah ada
        if (photoDriver.isNotEmpty &&
            photoDriver.toLowerCase() != 'null' &&
            photoDriver.toLowerCase() != 'undefined') {
          final url =
              '${GlobalData.baseUrlOri}photo_trucking/PHOTO_DRIVER/$photoDriver';
          if (mounted && _userPhotoUrl != url) {
            setState(() {
              _userPhotoUrl = url;
            });
          }
        }

        // 2. Query ke server untuk memastikan data terbaru:
        // select * from tblphotodriver where drvid=??? and photo_driver is not null
        if (drvid.isNotEmpty) {
          final uri = Uri.parse(
                  '${GlobalData.baseUrlOri}api/do/refference_master.jsp')
              .replace(queryParameters: {
            'method': 'get_photo_driver',
            'id': drvid,
          });
          final res =
              await http.get(uri).timeout(const Duration(seconds: 10));
          if (res.statusCode == 200) {
            final dynamic body = json.decode(res.body);
            if (body is List && body.isNotEmpty && body[0]['data'] != null) {
              final String fetchedPhoto = body[0]['data'].toString().trim();
              if (fetchedPhoto.isNotEmpty &&
                  fetchedPhoto.toLowerCase() != 'null' &&
                  fetchedPhoto.toLowerCase() != 'undefined') {
                await prefs.setString('photo_driver', fetchedPhoto);
                final url =
                    '${GlobalData.baseUrlOri}photo_trucking/PHOTO_DRIVER/$fetchedPhoto';
                if (mounted && _userPhotoUrl != url) {
                  setState(() {
                    _userPhotoUrl = url;
                  });
                }
              }
            }
          }
        }
      } else {
        // Karyawan: ambil dari foto enrollment
        // /usr/java/apache-tomcat-9.0.120/webapps/trucking/photo_trucking/PHOTO_FACE
        // select * from tblfaceenroll where kryid like '...'
        final kryid = (prefs.getString('kryid') ?? '').trim();
        final imeiid = (prefs.getString('androidID') ?? '').trim();

        // Cek cache prefs karyawan jika ada
        final cachedPhoto = (prefs.getString('photo_karyawan') ?? '').trim();
        if (cachedPhoto.isNotEmpty &&
            cachedPhoto.toLowerCase() != 'null' &&
            cachedPhoto.toLowerCase() != 'undefined') {
          if (mounted && _userPhotoUrl != cachedPhoto) {
            setState(() {
              _userPhotoUrl = cachedPhoto;
            });
          }
        }

        if (kryid.isNotEmpty || imeiid.isNotEmpty) {
          final uri = Uri.parse(
                  '${GlobalData.baseUrlProd}api/absensi/face_enroll.jsp')
              .replace(queryParameters: {
            'method': 'status',
            if (kryid.isNotEmpty) 'kryid': kryid,
            if (imeiid.isNotEmpty) 'imeiid': imeiid,
          });
          final res =
              await http.get(uri).timeout(const Duration(seconds: 10));
          if (res.statusCode == 200) {
            final dynamic jsonRes = json.decode(res.body);
            if (jsonRes is Map && jsonRes['data'] != null) {
              final data = jsonRes['data'];
              final String photoUrl =
                  (data['photo_url'] ?? '').toString().trim();
              final String photoFile =
                  (data['photo_file'] ?? '').toString().trim();
              String fullUrl = '';
              if (photoUrl.isNotEmpty &&
                  photoUrl.toLowerCase() != 'null' &&
                  photoUrl.toLowerCase() != 'undefined') {
                fullUrl = photoUrl.startsWith('http')
                    ? photoUrl
                    : '${GlobalData.baseUrlOri}$photoUrl';
              } else if (photoFile.isNotEmpty &&
                  photoFile.toLowerCase() != 'null' &&
                  photoFile.toLowerCase() != 'undefined') {
                fullUrl =
                    '${GlobalData.baseUrlOri}photo_trucking/PHOTO_FACE/$photoFile';
              }
              if (fullUrl.isNotEmpty) {
                await prefs.setString('photo_karyawan', fullUrl);
                if (mounted && _userPhotoUrl != fullUrl) {
                  setState(() {
                    _userPhotoUrl = fullUrl;
                  });
                }
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching user photo: $e');
    }
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryOrange.withOpacity(0.90),
            accentOrange.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: primaryOrange.withOpacity(0.25),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ViewProfileUser()),
              );
            },
            child: _buildUserAvatar(size: 50, radius: 25),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Datang,',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  firstName ?? 'User',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (loginname == 'DRIVER') ...[
                  SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 1; i <= 5; i++)
                        Icon(
                          (_driverTotalRate > 0 && i <= _driverStarCount)
                              ? Icons.star
                              : Icons.star_border,
                          size: 15,
                          color: (_driverTotalRate > 0 && i <= _driverStarCount)
                              ? Colors.yellow.shade400
                              : Colors.white.withOpacity(0.4),
                        ),
                      SizedBox(width: 5),
                      Text(
                        _driverTotalRate > 0
                            ? '${_driverAvgRate.toStringAsFixed(1)} (${_driverTotalRate})'
                            : 'Belum ada rating',
                        style: TextStyle(
                          color: _driverTotalRate > 0
                              ? Colors.yellow.shade300
                              : Colors.white.withOpacity(0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      loginname ?? 'Role',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    // âœ… ADDED: Badge untuk ADMIN/OP
                    if (username == "ADMIN" || getAkses("OP")) ...[
                      SizedBox(width: 8),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          username == "ADMIN" ? "ADMIN" : "OP",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (loginname == 'DRIVER') ...[
            GestureDetector(
              onTap: _showPointsDialog,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: Colors.yellow.shade300, size: 16),
                    SizedBox(width: 4),
                    Text(
                      '${points}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationBanner() {
    if (_notifications.isEmpty) return SizedBox.shrink();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryOrange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryOrange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.notifications, color: primaryOrange, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi Baru',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: darkOrange,
                  ),
                ),
                Text(
                  '${_notifications.length} notifikasi menunggu',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange.shade600,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _showNotificationList,
            child: Text(
              'Lihat',
              style: TextStyle(color: darkOrange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      margin: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildMenuGrid(),
          SizedBox(height: 16),
          if (login_type != "MIXER" &&
              loginname == 'DRIVER' &&
              data_list_do.isNotEmpty) ...[
            _buildScheduleCard(),
            SizedBox(height: 16),
          ] else if (login_type == "MIXER" && loginname == 'DRIVER') ...[
            if (data_list_do.isNotEmpty || _canScanQrLogkarStandby) ...[
              _buildScheduleCardMixer(),
              SizedBox(height: 16),
            ],
          ],
          _buildInfoCards(),
        ],
      ),
    );
  }

  Widget _buildMenuLoadStatus() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            if (!_menuLoaded)
              CircularProgressIndicator(color: primaryOrange),
            const SizedBox(height: 12),
            Text(
              _menuLoaded
                  ? 'Belum ada menu untuk akun ini.'
                  : _menuRequestFailed
                      ? 'Menunggu koneksi menu. Mencoba lagi otomatis...'
                      : 'Memuat menu...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            if (_menuRequestFailed && !_menuLoaded)
              TextButton(
                onPressed: _fetchMenusFromApi,
                child: const Text('Coba lagi'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryOrange
                      .withOpacity(0.1), // âœ… UPDATED: Orange theme
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.apps,
                    color: primaryOrange,
                    size: 20), // âœ… UPDATED: Orange theme
              ),
              SizedBox(width: 12),
              Text(
                'Menu Utama',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              Spacer(),
              if (_anpServiceList.length > 1)
                IconButton(
                  tooltip: 'Atur Menu',
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  icon: Icon(Icons.edit, color: primaryOrange, size: 20),
                  onPressed: _showMenuCustomizer,
                ),
              if (_anpServiceList.length > 1 && _additionalMenuList.isNotEmpty)
                SizedBox(width: 4),
              // ✅ ADDED: Indicator untuk menu tambahan
              if (_additionalMenuList.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '+${_additionalMenuList.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: darkOrange,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16),
          if (_isRunningInfoAllowedRole()) ...[
            _buildRunningInfoBanner(),
            SizedBox(height: 16),
          ],
          if (_mainMenuList.isEmpty) _buildMenuLoadStatus(),
          if (_mainMenuList.isNotEmpty) GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _mainMenuList.length,
            itemBuilder: (context, index) {
              return _buildMenuCard(_mainMenuList[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNewMenuBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.green.shade600,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        'NEW',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
    );
  }

  Widget _buildMenuCard(AnpService service) {
    // âœ… UPDATED: Special styling untuk menu "More"
    bool isMoreMenu = service.idKey == 999;

    return GestureDetector(
      onTap: () => _handleMenuTap(service),
      child: Container(
        decoration: BoxDecoration(
          color: isMoreMenu
              ? Colors.white.withOpacity(0.85)
              : Colors.white.withOpacity(0.60),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isMoreMenu
                ? primaryOrange.withOpacity(0.6)
                : Colors.white.withOpacity(0.85),
            width: isMoreMenu ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isMoreMenu
                  ? primaryOrange.withOpacity(0.2)
                  : Colors.black.withOpacity(0.02),
              blurRadius: isMoreMenu ? 8 : 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (service.color ?? Colors.grey).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    service.image,
                    color: service.color,
                    size: 22,
                  ),
                  if (service.showNewBadge)
                    Positioned(
                      left: -8,
                      top: -8,
                      child: _buildNewMenuBadge(),
                    ),
                  // âœ… ADDED: Badge untuk menu "More"
                  if (isMoreMenu && _additionalMenuList.isNotEmpty)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          _additionalMenuList.length.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  if (service.idKey == 35 &&
                      _aduanNotifCount > 0 &&
                      _isAduanHandlerForNotif())
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 14,
                        ),
                        child: Text(
                          _aduanNotifCount > 99
                              ? '99+'
                              : _aduanNotifCount.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              service.title!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isMoreMenu ? FontWeight.bold : FontWeight.w600,
                color: isMoreMenu ? darkOrange : Colors.grey.shade700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // âœ… ADDED: Function untuk menampilkan menu tambahan
  void _showMoreMenuModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryOrange, darkOrange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(Icons.apps, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Menu Tambahan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_additionalMenuList.length} Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Menu Grid
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16),
                child: _additionalMenuList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.menu,
                                size: 64, color: Colors.grey.shade400),
                            SizedBox(height: 16),
                            Text(
                              'Tidak ada menu tambahan',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _additionalMenuList.length,
                        itemBuilder: (context, index) {
                          return _buildAdditionalMenuCard(
                              _additionalMenuList[index]);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalMenuCard(AnpService service) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Close modal
        _handleMenuTap(service); // Handle menu action
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryOrange.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: primaryOrange.withOpacity(0.1),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (service.color ?? Colors.grey).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    service.image,
                    color: service.color,
                    size: 22,
                  ),
                  if (service.showNewBadge)
                    Positioned(
                      left: -8,
                      top: -8,
                      child: _buildNewMenuBadge(),
                    ),
                  if (service.idKey == 35 &&
                      _aduanNotifCount > 0 &&
                      _isAduanHandlerForNotif())
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _aduanNotifCount > 99
                              ? '99+'
                              : _aduanNotifCount.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              service.title!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.schedule, color: Colors.green, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Jadwal Hari Ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(
                  extended ? Icons.expand_less : Icons.expand_more,
                  color: Colors.grey.shade600,
                ),
                onPressed: () {
                  setState(() {
                    extended = !extended;
                  });
                },
              ),
            ],
          ),
          if (extended) ...[
            SizedBox(height: 16),
            Container(
              height: 300,
              child: ListView.builder(
                itemCount: data_list_do.length,
                itemBuilder: (context, index) {
                  final item = data_list_do[index];
                  return _buildScheduleItem(item); //HISTORY
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleCardMixer() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.schedule, color: Colors.green, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Jadwal Hari Ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(
                  extended ? Icons.expand_less : Icons.expand_more,
                  color: Colors.grey.shade600,
                ),
                onPressed: () {
                  setState(() {
                    extended = !extended;
                  });
                },
              ),
            ],
          ),
          if (extended) ...[
            SizedBox(height: 16),
            if (data_list_do.isNotEmpty)
              Container(
                height: 300,
                child: ListView.builder(
                  itemCount: data_list_do.length,
                  itemBuilder: (context, index) {
                    final item = data_list_do[index];
                    return _buildScheduleItemMixer(item); //HISTORY
                  },
                ),
              )
            else if (_canScanQrLogkarStandby)
              _buildStandbyScheduleItemMixer(),
          ],
        ],
      ),
    );
  }

  Widget _buildStandbyScheduleItemMixer() {
    final vhc =
        _scanQrLogkarStandbyData?['vhcid']?.toString().isNotEmpty == true
            ? _scanQrLogkarStandbyData!['vhcid'].toString()
            : (sharedPreferences?.getString("vhcid") ?? vhcnopol);
    final displayVhc = (vhc.isNotEmpty && vhc != 'null') ? vhc : '-';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryOrange,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'STANDBY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Spacer(),
              Text(
                displayVhc,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Belum ada DO aktif. Kendaraan standby & absensi hari ini valid.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _handleScanQrLogkarMixer({
                'vehicle_id': displayVhc,
                'status_do_mixer': 'STANDBY',
              }),
              icon: const Icon(Icons.qr_code_scanner,
                  size: 16, color: Colors.white),
              label: const Text(
                'SCAN QR LOGKAR',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(dynamic item) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryOrange,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  item['do_number'] ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Spacer(),
              Text(
                item['tgl_do'] ?? '',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'From: ${item['origin'] ?? ''}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          Text(
            'To: ${item['destination'] ?? ''}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleScheduleAction(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    item['incustomer'].toString() == "1"
                        ? "Terima DO"
                        : "Close DO",
                    style: TextStyle(fontSize: 11, color: Colors.white),
                  ), //
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _viewHistory(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    'History',
                    style: TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItemMixer(dynamic item) {
    final String statusDo =
        (item['status_do_mixer'] ?? '').toString().toUpperCase();
    final bool isOutpoolDone = statusDo == 'INCUSTOMER' ||
        statusDo == 'INUNLOADING' ||
        statusDo == 'OUTUNLOADING' ||
        statusDo == 'CLOSE';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryOrange,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  item['do_number'] ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Spacer(),
              Text(
                item['tgl_do'] ?? '',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'From: ${item['origin'] ?? ''}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          Text(
            'To: ${item['destination'] ?? ''}',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isUpdatingStatusMixer
                      ? null
                      : () => _handleScheduleActionMixer(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isUpdatingStatusMixer ? Colors.grey : primaryOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: _isUpdatingStatusMixer
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          item['status_do_mixer'].toString() == "INLOADING"
                              ? "INLOADING"
                              : item['status_do_mixer'].toString() == "OUTLOADING"
                                  ? "OUTLOADING"
                                  : item['status_do_mixer'].toString() == "OUTPOOL"
                                      ? "OUTPOOL"
                                      : item['status_do_mixer'].toString() ==
                                              "INCUSTOMER"
                                          ? "INCUSTOMER"
                                          : item['status_do_mixer'].toString() ==
                                                  "INUNLOADING"
                                              ? "INUNLOADING"
                                              : item['status_do_mixer'].toString() ==
                                                      "OUTUNLOADING"
                                                  ? "OUTUNLOADING"
                                                  : "Close DO",
                          style: const TextStyle(fontSize: 11, color: Colors.white),
                        ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _viewHistoryMixer(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    'History',
                    style: TextStyle(fontSize: 11, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          if (_canScanQrLogkarStandby && !isOutpoolDone) ...[
            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _handleScanQrLogkarMixer(item),
                icon: const Icon(Icons.qr_code_scanner,
                    size: 16, color: Colors.white),
                label: const Text(
                  'SCAN QR LOGKAR',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E88E5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCards() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryOrange
                      .withOpacity(0.1), // âœ… UPDATED: Orange theme
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline,
                    color: primaryOrange,
                    size: 20), // âœ… UPDATED: Orange theme
              ),
              SizedBox(width: 12),
              Text(
                'Informasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildInfoContent(),
        ],
      ),
    );
  }

  Widget _buildInfoContent() {
    if (loginname == "DRIVER") {
      return _buildDriverInfo();
    } else {
      return _buildStaffInfo();
    }
  }

  Widget _buildDriverInfo() {
    var fromKir = '';
    var toKir = '';
    var fromSTNK = '';
    var toSTNK = '';
    var fromSIM = '';
    var toSIM = '';
    print("Detail info");
    print(data);
    for (var i = 0; i < data.length; i++) {
      if (data[i]['name'] != null) {
        if (data[i]['name'] == 'status_unit') {
          // Antisipasi jika 'nopol' null agar tidak melempar type 'Null' is not a subtype of type 'String'
          vhcid_units = data[i]['nopol']?.toString() ?? '';
          var nopol = data[i]['nopol'] == null ? "" : data[i]['nopol'] + " ";
          status_unit = data[i]['status'] == null
              ? ''
              : nopol + data[i]['status'].toString().toUpperCase();
          sharedPreferences?.setString('status_unit', status_unit);
          sharedPreferences?.setString('vhcid_units', vhcid_units);
        } else if (data[i]['name'] == 'sim') {
          fromSIM = data[i]['from'] == null
              ? ''
              : data[i]['from'].toString().toUpperCase();
          toSIM = data[i]['to'] == null
              ? ''
              : data[i]['to'].toString().toUpperCase();
        } else if (data[i]['name'] == 'stnk') {
          fromSTNK = data[i]['from'] == null
              ? ''
              : data[i]['from'].toString().toUpperCase();
          toSTNK = data[i]['to'] == null
              ? ''
              : data[i]['to'].toString().toUpperCase();
        } else if (data[i]['name'] == 'kir') {
          fromKir = data[i]['from'] == null
              ? ''
              : data[i]['from'].toString().toUpperCase();
          toKir = data[i]['to'] == null
              ? ''
              : data[i]['to'].toString().toUpperCase();
        }
      }
    }

    return Column(
      children: [
        _buildInfoItem(Icons.directions_car, 'Status Unit/QR Pertamina',
            status_unit, primaryOrange, // âœ… UPDATED: Orange theme
            onTap: () => _navigateToPhotoUnits("STATUS_UNIT", vhcid_units)),
        _buildInfoItem(
            Icons.card_membership, 'SIM', '${fromSIM}-${toSIM}', Colors.green,
            onTap: () => _navigateToPhoto("SIM")),
        _buildInfoItem(Icons.assignment, 'STNK', '${fromSTNK}-${toSTNK}',
            accentOrange, // âœ… UPDATED: Orange theme
            onTap: () => _navigateToPhoto("STNK")),
        _buildInfoItem(
            Icons.confirmation_number, 'KIR', '${fromKir}-${toKir}', Colors.red,
            onTap: () => _navigateToPhoto("KIR")),
        _buildInfoItem(Icons.family_restroom, 'Foto Keluarga',
            'Tap untuk lihat', Colors.purple,
            onTap: () => _navigateToPhoto("FAMILY")),
        _buildInfoItem(Icons.home, 'Domisili', 'Tap untuk lihat', Colors.indigo,
            onTap: () => _navigateToPhoto("DOMISILI")),
      ],
    );
  }
  //ERRO

  Widget _buildStaffInfo() {
    var out_standing_jobs = "0";
    if (loginname == "MECHANIC") {
      for (var i = 0; i < data.length; i++) {
        if (data[i]['status'] != null && data[i]['status'] != 'null') {
          out_standing_jobs = data[i]['status'];
        }
      }
    }

    return Column(
      children: [
        if (loginname == "MECHANIC")
          _buildInfoItem(Icons.handyman, 'Outstanding Jobs', out_standing_jobs,
              primaryOrange, // âœ… UPDATED: Orange theme
              onTap: () => _navigateToWoMCN()),
        _buildInfoItem(Icons.work, 'Storing', storing, primaryOrange,
            onTap: () => _navigateToListAbsensi('storing')),
        _buildInfoItem(Icons.check_circle, 'Hadir', hadir, Colors.green,
            onTap: () => _navigateToListAbsensi('hadir')),
        _buildInfoItem(Icons.sick, 'Sakit', sakit, Colors.red,
            onTap: () => _navigateToListAbsensi('sakit')),
        _buildInfoItem(Icons.schedule, 'Izin', izin, accentOrange,
            onTap: () => _navigateToListAbsensi('izin')),
        _buildInfoItem(Icons.people, 'Cuti', cuti, Colors.purple,
            onTap: () => _navigateToListAbsensi('cuti')),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String value, Color color,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 8),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  if (value.isNotEmpty)
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 8,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBottomNavItem(
              icon: Icons.work_outline,
              activeIcon: Icons.work,
              label: 'Storing',
              index: 0,
              badge: countNotif,
            ),
            if (_canManageAttendanceQr()) _buildAttendanceQrNavItem(),
            _buildBottomNavItem(
              icon: Icons.pin_drop_outlined,
              activeIcon: Icons.pin_drop,
              label: 'Maps',
              index: 1,
            ),
            _buildBottomNavItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Profile',
              index: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceQrNavItem() {
    return Flexible(
      child: GestureDetector(
        onTap: _showAttendanceQrSheet,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.qr_code_scanner,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
              ),
              SizedBox(height: 2),
              Flexible(
                child: Text(
                  "QRATT",
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center, //
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBarOLd() {
    return Container(
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildBottomNavItem(
                icon: Icons.work_outline,
                activeIcon: Icons.work,
                label: 'Storing',
                index: 0,
                badge: countNotif,
              ),
              _buildBottomNavItem(
                icon: Icons.pin_drop_outlined,
                activeIcon: Icons.pin_drop,
                label: 'Maps',
                index: 1,
              ),
              _buildBottomNavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
                index: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required IconData activeIcon,
    String? label,
    int? index,
    int badge = 0,
  }) {
    bool isActive = pageIndex == index;
    return Flexible(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            pageIndex = index!;
            selectedIndexBottom = index!;
          });
          UpdateMenuBottom();
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? primaryOrange
                              .withOpacity(0.1) // âœ… UPDATED: Orange theme
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isActive ? activeIcon : icon,
                      color: isActive
                          ? primaryOrange
                          : Colors.grey.shade600, // âœ… UPDATED: Orange theme
                      size: 20,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          badge.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 2),
              Flexible(
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: 9,
                    color: isActive
                        ? primaryOrange
                        : Colors.grey.shade600, // âœ… UPDATED: Orange theme
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Methods and Navigation
  Future<void> _refreshData() async {
    await Future.delayed(Duration(seconds: 1));
    setState(() {
      //getDataPreference();
      GetAbsensiSummary();
      GetCountStoring();
      GetListDo();
      if (loginname == "DRIVER") {
        fetchPoints();
        _fetchDriverRating();
      }
    });
    await _fetchMenusFromApi();
    _loadSavedBackground();
    _fetchRunningInfo();
    _fetchUserPhoto();
  }

  void _showNotificationList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryOrange, // âœ… UPDATED: Orange theme
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Semua Notifikasi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off,
                              size: 64, color: Colors.grey.shade400),
                          SizedBox(height: 16),
                          Text(
                            'Tidak ada notifikasi',
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: _notifications.length,
                      itemBuilder: (context, index) {
                        final notification = _notifications[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryOrange.withOpacity(
                                    0.1), // âœ… UPDATED: Orange theme
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.notifications,
                                  color: primaryOrange,
                                  size: 20), // âœ… UPDATED: Orange theme
                            ),
                            title: Text(
                              notification.note_verifikasi ?? 'No Title',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            subtitle: Text(
                              notification.p2hnumber ?? 'No Message',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.close,
                                  color: Colors.red, size: 20),
                              onPressed: () {
                                _notificationService
                                    .removeNotification(notification.id);
                              },
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              _handleNotificationTap(notification);
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPointsDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );
    await fetchPointsList();
    Navigator.of(context).pop();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Row(
            children: [
              Icon(Icons.star,
                  color: primaryOrange), // âœ… UPDATED: Orange theme
              SizedBox(width: 8),
              Text('Detail Points'),
            ],
          ),
          content: Container(
            height: 300,
            width: double.maxFinite,
            child: pointDetails.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star_border, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Belum ada points',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: pointDetails.length,
                    itemBuilder: (context, index) {
                      final item = pointDetails[index];
                      return Container(
                        padding: EdgeInsets.all(12),
                        margin: EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: primaryOrange
                              .withOpacity(0.1), // âœ… UPDATED: Orange theme
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: primaryOrange.withOpacity(
                                  0.3)), // âœ… UPDATED: Orange theme
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row(
                            //   children: [
                            //     Container(
                            //       padding: EdgeInsets.all(4),
                            //       decoration: BoxDecoration(
                            //         color: primaryOrange.withOpacity(0.2),
                            //         borderRadius: BorderRadius.circular(4),
                            //       ),
                            //       child: Icon(Icons.star,
                            //           color: primaryOrange, size: 16),
                            //     ),
                            //     SizedBox(width: 8),
                            //     Expanded(
                            //       // biar teks bisa pisah kiri-kanan
                            //       child: Row(
                            //         mainAxisAlignment:
                            //         MainAxisAlignment.spaceBetween,
                            //         children: [
                            //           // Selalu tampil poin utama
                            //           Text(
                            //             "${item['points']} Points",
                            //             style: TextStyle(
                            //               fontWeight: FontWeight.bold,
                            //               color: darkOrange,
                            //             ),
                            //           ),
                            //
                            //           // Jika ada cancel_point, tampilkan di kanan
                            //           if (item['cancel_point'] != null &&
                            //               item['cancel_point']
                            //                   .toString()
                            //                   .isNotEmpty)
                            //             Text(
                            //               "${item['cancel_point']} Points",
                            //               style: TextStyle(
                            //                 fontWeight: FontWeight.bold,
                            //                 color: darkOrange,
                            //               ),
                            //             ),
                            //         ],
                            //       ),
                            //     ),
                            //   ],
                            // ),
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: primaryOrange.withOpacity(
                                        0.2), // âœ… UPDATED: Orange theme
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(Icons.star,
                                      color: primaryOrange,
                                      size: 16), // âœ… UPDATED: Orange theme
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "${item['points']} Points",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        darkOrange, // âœ… UPDATED: Orange theme
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Type: ${item['point_type']}",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            ),
                            Text(
                              "Date: ${item['date_time']}",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              child: Text('Tutup'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text('Cek Reward'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange, // âœ… UPDATED: Orange theme
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(
                    context,
                    redirectToDashboard: false)) {
                  return;
                }
                SharedPreferences prefs = await SharedPreferences.getInstance();
                Navigator.of(context).pop();
                var drvid = prefs.getString('drvid') ?? '';
                var name = prefs.getString('name') ?? '';
                var locid = prefs.getString('locid') ?? '';
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RewardTabsPage(
                      driverPoints: points,
                      driverId: drvid,
                      createdBy: name,
                      locId: locid,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _onWillPop() async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            titlePadding: EdgeInsets.fromLTRB(24, 24, 24, 10),
            contentPadding: EdgeInsets.fromLTRB(24, 10, 24, 20),
            actionsPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            title: Row(
              children: [
                Icon(Icons.logout, color: Color(0xFFFF8C42)),
                SizedBox(width: 10),
                Text(
                  'Keluar Aplikasi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            content: Text(
              'Apakah Anda yakin ingin keluar dari aplikasi?',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            actions: [
              // Tombol Tidak
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text('Tidak'),
              ),

              // Tombol Ya
              ElevatedButton(
                onPressed: () async {
                  SharedPreferences preferences =
                      await SharedPreferences.getInstance();
                  final savedAndroidId = preferences.getString('androidID');
                  final savedUsername = preferences.getString('username');
                  await DmsSession.logout(preferences);
                  if (savedAndroidId != null && savedAndroidId.isNotEmpty) {
                    await preferences.setString('androidID', savedAndroidId);
                  }
                  if (savedUsername != null && savedUsername.isNotEmpty) {
                    await preferences.setString('username', savedUsername);
                  }

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                    (Route<dynamic> route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF8C42), // Orange soft
                  elevation: 2,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Ya',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        )) ??
        false;
  }

  Future<bool> _onWillPopOL() async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: Text('Keluar Aplikasi?'),
            content: Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child:
                      Text('Tidak', style: TextStyle(color: Colors.black38))),
              ElevatedButton(
                onPressed: () async {
                  SharedPreferences preferences =
                      await SharedPreferences.getInstance();
                  final savedAndroidId = preferences.getString('androidID');
                  final savedUsername = preferences.getString('username');
                  await DmsSession.logout(preferences);
                  if (savedAndroidId != null && savedAndroidId.isNotEmpty) {
                    await preferences.setString('androidID', savedAndroidId);
                  }
                  if (savedUsername != null && savedUsername.isNotEmpty) {
                    await preferences.setString('username', savedUsername);
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                    (Route<dynamic> route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Ya', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        )) ??
        false;
  }

  // Navigation methods
  void _navigateToPhoto(String viewName) async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("view_name", viewName);
    EasyLoading.show();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ViewPhotoVehicle()),
    );
  }

  void _navigateToPhotoUnits(String viewName, String vehicle_id) async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("view_name", viewName);
    prefs.setString("vehicle_id", vehicle_id);
    EasyLoading.show();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ViewPhotoVehicle()),
    );
  }

  void _showAlert(
      BuildContext? ctx, int type, String message, String colorInfo) {
    if (ctx != null) alert(ctx, type, message, colorInfo); //
  }

  void _navigateToWoMCN() async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    EasyLoading.show();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ViewListWoMCN()),
    );
  }

  void _navigateToListAbsensi(String method) async {
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }
    print(method);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListAbsensiKaryawanV1(method: method),
      ),
    );
  }

  Future<bool> _checkImeiDriver(String drvid) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final imeiidPref =
          (prefs.getString("androidID") ?? prefs.getString("imeiid") ?? "")
              .trim();
      final cleanDrvid = drvid.trim();
      if (cleanDrvid.isEmpty) {
        if (EasyLoading.isShow) EasyLoading.dismiss();
        alert(globalScaffoldKey.currentContext ?? context, 0,
            "Data driver (DRVID) tidak ditemukan.", "error");
        return false;
      }
      if (imeiidPref.isEmpty) {
        if (EasyLoading.isShow) EasyLoading.dismiss();
        alert(globalScaffoldKey.currentContext ?? context, 0,
            "IMEI / Device ID tidak ditemukan di perangkat.", "error");
        return false;
      }

      final uri =
          Uri.parse('${GlobalData.baseUrlProd}api/do/do_diterima_v2.jsp')
              .replace(queryParameters: {
        'method': 'check-imei-driver',
        'drvid': cleanDrvid,
        'imeiid': imeiidPref,
      });

      final response =
          await http.get(uri, headers: {"Accept": "application/json"});
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        final bool isAllowed = result['allowed'] == true ||
            (result['status'] != null &&
                result['status'].toString().toLowerCase() == 'success');
        if (isAllowed) {
          return true;
        } else {
          if (EasyLoading.isShow) EasyLoading.dismiss();
          final message = result['message']?.toString() ??
              'IMEIID Handphone tidak sesuai dengan data driver. Transaksi ditolak.';
          alert(
              globalScaffoldKey.currentContext ?? context, 0, message, "error");
          return false;
        }
      } else {
        if (EasyLoading.isShow) EasyLoading.dismiss();
        alert(globalScaffoldKey.currentContext ?? context, 0,
            "Gagal validasi IMEI driver (${response.statusCode})", "error");
        return false;
      }
    } catch (e) {
      if (EasyLoading.isShow) EasyLoading.dismiss();
      alert(globalScaffoldKey.currentContext ?? context, 0,
          "Terjadi kesalahan saat validasi IMEI: $e", "error");
      return false;
    }
  }

  void _handleScheduleAction(dynamic item) async {
    print("nameButton ${item['incustomer'].toString()}");
    EasyLoading.show(status: 'Memvalidasi perangkat...');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String drvid =
        (item['driver_id'] ?? item['drvid'] ?? prefs.getString('drvid') ?? '')
            .toString()
            .trim();

    bool isImeiValid = await _checkImeiDriver(drvid);
    if (!isImeiValid) {
      return;
    }
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }

    if (item['incustomer'].toString() == "2") {
      GetVhcidDo();
      Timer(Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmSetKmByDriver()),
        );
      });
    } else {
      if (item['incustomer'].toString() == "1") {
        Timer(Duration(seconds: 1), () {
          var isOK = globals.akses_pages == null
              ? globals.akses_pages
              : globals.akses_pages.where(
                  (x) => x == "OP" || x == "OK" || x == "OT" || x == "UA");
          if (loginname == "DRIVER") {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ViewListDo()),
            );
          } else if (_isAdminUser || (isOK != null && isOK.length > 0)) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ViewListDoOpr()),
            );
          } else {
            alert(context, 0, "Anda tidak punya akses", "error");
          }
        });
      }
    }
  }

  String _logkarBaseUrl(String apiLokar) {
    final trimmed = apiLokar.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  int? _parseDoIdFromJson(dynamic body) {
    if (body == null) {
      return null;
    }
    if (body is int) {
      return body > 0 ? body : null;
    }
    if (body is num) {
      final value = body.toInt();
      return value > 0 ? value : null;
    }
    if (body is String) {
      final parsed = int.tryParse(body.trim());
      if (parsed != null && parsed > 0) {
        return parsed;
      }
      return null;
    }
    // Response Logkar: "data": [ { "do_id": 59332, ... } ]
    if (body is List) {
      for (final item in body) {
        final parsed = _parseDoIdFromJson(item);
        if (parsed != null && parsed > 0) {
          return parsed;
        }
      }
      return null;
    }
    if (body is Map) {
      final candidates = <dynamic>[
        body['do_id'],
        body['doId'],
        body['id'],
      ];
      final data = body['data'];
      if (data is Map) {
        candidates.add(data['do_id']);
        candidates.add(data['doId']);
        candidates.add(data['id']);
      } else if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map) {
          candidates.add(first['do_id']);
          candidates.add(first['doId']);
          candidates.add(first['id']);
        }
        candidates.add(data);
      }
      for (final c in candidates) {
        final parsed = _parseDoIdFromJson(c);
        if (parsed != null && parsed > 0) {
          return parsed;
        }
      }
      if (data != null) {
        return _parseDoIdFromJson(data);
      }
    }
    return null;
  }

  String _buildLogkarRequestCode(String clientId, String apiToken) {
    final raw = '#$clientId#$apiToken#';
    return sha256.convert(utf8.encode(raw)).toString();
  }

  Future<int?> _getLogkarDoId({
    required String apiLokar,
    required String clientId,
    required String apiToken,
    required String doNo,
  }) async {
    if (doNo.trim().isEmpty) {
      print('logkar do_no kosong');
      return null;
    }
    final base = _logkarBaseUrl(apiLokar);
    if (base.isEmpty) {
      return null;
    }
    final requestCode = _buildLogkarRequestCode(clientId, apiToken);
    final uri = Uri.parse('$base/orders/do/get');
    final body = json.encode({
      'do_no': doNo,
      'request_code': requestCode,
    }); //
    print('logkar get do_id url: $uri');
    print('logkar get do_id body: $body');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': apiToken,
      },
      body: body,
    );
    print('logkar get do_id response: ${response.statusCode} ${response.body}');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }
    try {
      final dynamic decoded = json.decode(response.body);
      final doId = _parseDoIdFromJson(decoded);
      if (doId == null || doId <= 0) {
        print('logkar do_id tidak ditemukan untuk do_no: $doNo');
      }
      return doId;
    } catch (e) {
      print('logkar parse do_id error: $e');
      return null;
    }
  }

  String _parseLogkarResponseMessage(String body) {
    if (body.trim().isEmpty) {
      return '';
    }
    try {
      final dynamic decoded = json.decode(body);
      if (decoded is Map) {
        final status = decoded['status']?.toString() ?? '';
        final data = decoded['data']?.toString() ?? '';
        final code = decoded['code']?.toString() ?? '';
        final accessTime = decoded['accessTime']?.toString() ?? '';
        final parts = <String>[];
        if (status.isNotEmpty) parts.add('Status: $status');
        if (data.isNotEmpty) parts.add('Data: $data');
        if (code.isNotEmpty) parts.add('Code: $code');
        if (accessTime.isNotEmpty) parts.add('Waktu: $accessTime');
        if (parts.isNotEmpty) {
          return parts.join('\n');
        }
      }
    } catch (_) {}
    return body;
  }

  Future<({bool ok, String message})> _sendLokarOrderPosition({
    required String apiLokar,
    required String clientId,
    required String apiToken,
    required String no_do,
    required String latitude,
    required String longitude,
  }) async {
    if (apiLokar.trim().isEmpty) {
      return (ok: false, message: 'URL API Logkar kosong.');
    }
    if (clientId.trim().isEmpty || apiToken.trim().isEmpty) {
      return (
        ok: false,
        message:
            'Client ID atau API Token Logkar belum tersedia. Silakan login ulang.',
      );
    }
    if (no_do.trim().isEmpty) {
      return (ok: false, message: 'Nomor DO kosong.');
    }
    final doId = await _getLogkarDoId(
      apiLokar: apiLokar,
      clientId: clientId,
      apiToken: apiToken,
      doNo: no_do,
    );
    if (doId == null || doId <= 0) {
      return (
        ok: false,
        message:
            'do_id Logkar tidak ditemukan untuk DO:\n$no_do\n\nPastikan DO sudah terdaftar di Logkar.',
      );
    }
    final base = _logkarBaseUrl(apiLokar);
    final uri = Uri.parse('$base/transporter/order/position');
    final requestCode = _buildLogkarRequestCode(clientId, apiToken);
    final body = json.encode({
      'request_code': requestCode,
      'do_id': doId,
      'latitude': latitude,
      'longitude': longitude,
    });
    print('lokar position url: $uri');
    print('lokar position body: $body');
    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': apiToken,
        },
        body: body,
      );
      print('lokar position response: ${response.statusCode} ${response.body}');
      final detail = _parseLogkarResponseMessage(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return (
          ok: true,
          message:
              'Posisi berhasil dikirim ke Logkar.\n\nDO: $no_do\ndo_id: $doId\nLat: $latitude\nLon: $longitude${detail.isNotEmpty ? '\n\n$detail' : ''}',
        );
      }
      return (
        ok: false,
        message:
            'Gagal mengirim posisi ke Logkar.\n\nDO: $no_do\ndo_id: $doId\nHTTP: ${response.statusCode}${detail.isNotEmpty ? '\n\n$detail' : ''}',
      );
    } catch (e) {
      return (
        ok: false,
        message:
            'Gagal mengirim posisi ke Logkar.\n\nDO: $no_do\ndo_id: $doId\nError: $e',
      );
    }
  }

  Future<void> _showLogkarPositionDialog({
    required bool success,
    required String message,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(
              success ? Icons.check_circle_outline : Icons.error_outline,
              color: success ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 8),
            Expanded(
              child:
                  Text(success ? 'Logkar Position' : 'Logkar Position Gagal'),
            ),
          ],
        ),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleScheduleActionMixer(dynamic item) async {
    // Debouncing: cegah multi-tap / double tap dalam interval 1.5 detik atau saat request sedang berjalan
    final int nowTap = DateTime.now().millisecondsSinceEpoch;
    if (_isUpdatingStatusMixer || (nowTap - _lastMixerActionTapTimestamp < 1500)) {
      print('DEBOUNCE: _handleScheduleActionMixer diabaikan (sedang memproses atau tap beruntun).');
      return;
    }
    _lastMixerActionTapTimestamp = nowTap;
    if (mounted) {
      setState(() {
        _isUpdatingStatusMixer = true;
      });
    } else {
      _isUpdatingStatusMixer = true;
    }

    var items = item['status_do_mixer'].toString() == "INLOADING"
        ? "INLOADING"
        : item['status_do_mixer'].toString() == "OUTLOADING"
            ? "OUTLOADING"
            : item['status_do_mixer'].toString() == "OUTPOOL"
                ? "OUTPOOL"
                : item['status_do_mixer'].toString() == "INCUSTOMER"
                    ? "INCUSTOMER"
                    : item['status_do_mixer'].toString() == "INUNLOADING"
                        ? "INUNLOADING"
                        : item['status_do_mixer'].toString() == "OUTUNLOADING"
                            ? "OUTUNLOADING"
                            : "Close DO";
    try {
      sharedPreferences ??= await SharedPreferences.getInstance();
      final String drvid = (item['driver_id'] ??
              item['drvid'] ??
              sharedPreferences!.getString("drvid") ??
              '')
          .toString()
          .trim();
      if (drvid.isEmpty) {
        if (mounted) setState(() => _isUpdatingStatusMixer = false); else _isUpdatingStatusMixer = false;
        alert(globalScaffoldKey.currentContext!, 0,
            "Data driver tidak ditemukan", "error");
        return;
      }

      // Validasi IMEI driver berdasarkan DRVID
      EasyLoading.show(
        status: 'Memvalidasi perangkat...',
        maskType: EasyLoadingMaskType.black,
      );
      bool isImeiValid = await _checkImeiDriver(drvid);
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      if (!isImeiValid) {
        if (mounted) setState(() => _isUpdatingStatusMixer = false); else _isUpdatingStatusMixer = false;
        return;
      }

      if (items.toString() == "OUTUNLOADING") {
        final logkarNoDo = item['do_number']?.toString() ?? '';
        if (logkarNoDo.isNotEmpty) {
          sharedPreferences ??= await SharedPreferences.getInstance();
          await sharedPreferences!.setString('logkar_mixer_no_do', logkarNoDo);
        }
        if (mounted) setState(() => _isUpdatingStatusMixer = false); else _isUpdatingStatusMixer = false;
        GetVhcidDo();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ViewListDoMixer(logkarNoDo: logkarNoDo),
            ),
          );
        });
        return;
      } else if (items.toString().toUpperCase() == "CLOSE DO") {
        final logkarNoDo = item['do_number']?.toString().trim() ?? '';
        if (logkarNoDo.isNotEmpty) {
          sharedPreferences ??= await SharedPreferences.getInstance();
          await sharedPreferences!.setString('logkar_mixer_no_do', logkarNoDo);
          await sharedPreferences!.setString('do_maps', logkarNoDo);
          print('LOGKAR save android do_number (Close DO)=$logkarNoDo');
        }
        if (mounted) setState(() => _isUpdatingStatusMixer = false); else _isUpdatingStatusMixer = false;
        GetVhcidDo();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FrmSetKmByDoMixer(
                vehilce: item['nopol'],
                vhckm: item['vhckm'],
                bujnbr: item['bujnbr'],
                do_number: item['do_number'],
                driver_id: item['driver_id'] ?? drvid,
              ),
            ),
          );
        });
        return;
      }
      print(item['status_do_mixer']);

      // no_do Logkar = item['do_number'] (sama yang dikirim ke update_status_do_mixerv2.jsp)
      final String androidDoNumber = item['do_number']?.toString().trim() ?? '';
      if (androidDoNumber.isNotEmpty) {
        await sharedPreferences!
            .setString('logkar_mixer_no_do', androidDoNumber);
        await sharedPreferences!.setString('do_maps', androidDoNumber);
        print('LOGKAR save android do_number=$androidDoNumber');
      }

      final String statusDoMixer = item['status_do_mixer']?.toString() ?? '';
      final bool isInloading = statusDoMixer.toUpperCase() == 'INLOADING';

      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Konfirmasi'),
          content: Text(isInloading
              ? 'Yakin update status INLOADING DO mixer ini?'
              : 'Yakin update status DO mixer ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Tidak'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya'),
            ),
          ],
        ),
      );

      if (confirm != true) {
        if (mounted) setState(() => _isUpdatingStatusMixer = false); else _isUpdatingStatusMixer = false;
        return;
      }

      EasyLoading.show(
        status: isInloading
            ? 'Memproses update status INLOADING...'
            : 'Memproses update status DO mixer...',
        maskType: EasyLoadingMaskType.black,
      );

      var gpsResult = await GpsSecurityChecker.checkGpsSecurity();
      if (!mounted) {
        return;
      }
      // var latitude = -6.453855; //gpsResult["latitude"] ?? 0;
      // var longitude = 106.8677426; //gpsResult["longitude"] ?? 0;

      var latitude = gpsResult["latitude"] ?? 0;
      var longitude = gpsResult["longitude"] ?? 0;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var api_lokar = prefs.getString("api_lokar") ?? '';
      // Pastikan no_do Logkar = do_number dari Android (bukan dlodetail)
      final String doNumberAndroid = item['do_number']?.toString().trim() ?? '';
      final String bujnbrAndroid = item['bujnbr']?.toString().trim() ?? '';
      final String statusMixer = item['status_do_mixer']?.toString() ?? '';
      final String bujDest = item['bujdestination']?.toString() ?? '';
      if (doNumberAndroid.isNotEmpty) {
        await prefs.setString('logkar_mixer_no_do', doNumberAndroid);
        await prefs.setString('do_maps', doNumberAndroid);
      }
      final String imeiidPref =
          (prefs.getString("androidID") ?? prefs.getString("imeiid") ?? "")
              .trim();

      // Untuk INLOADING hanya update tblbuJ_MIX via update_inloading_mixer.jsp
      // Status lainnya tetap melalui update_status_do_mixerv2_v2.jsp
      final String endpointPath = isInloading
          ? '${GlobalData.baseUrl}api/do_mixer/update_inloading_mixer.jsp'
          : '${GlobalData.baseUrl}api/do_mixer/update_status_do_mixerv2_v2.jsp';

      final Map<String, String> qParams = isInloading
          ? {
              'method': 'update-inloading-mixer',
              'do_number': doNumberAndroid,
              'bujnbr': bujnbrAndroid,
              'latitude': latitude.toString(),
              'longitude': longitude.toString(),
              'drvid': drvid,
              'imeiid': imeiidPref,
              'userid': loginname?.toString() ?? '',
            }
          : {
              'method': 'update-status-do-mixer',
              'api_lokar': api_lokar,
              'do_number': doNumberAndroid,
              'bujnbr': bujnbrAndroid,
              'status_do_mixer': statusMixer,
              'latitude': latitude.toString(),
              'longitude': longitude.toString(),
              'bujdestination': bujDest,
              'userid': loginname?.toString() ?? '',
              'drvid': drvid,
              'imeiid': imeiidPref,
            };

      final Uri myUri =
          Uri.parse(endpointPath).replace(queryParameters: qParams);
      print('LOGKAR JSP url: $myUri');
      print(
          'LOGKAR JSP do_number(android)=$doNumberAndroid bujnbr=$bujnbrAndroid');
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (!mounted) {
        return;
      }

      if (response.statusCode == 200) {
        var result = json.decode(response.body);
        var status = result["status"]?.toString() ?? "";
        var message = result["message"]?.toString() ?? "";

        if (status.toLowerCase() == "success") {
          showDialog(
            context: globalScaffoldKey.currentContext!,
            builder: (ctx) => AlertDialog(
              title: Text("Success"),
              content: Text(
                  message.isNotEmpty ? message : "Update status DO berhasil"),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    GetListDo();
                  },
                  child: Text("OK"),
                ),
              ],
            ),
          );
        } else {
          alert(globalScaffoldKey.currentContext!, 0,
              message.isNotEmpty ? message : "Gagal update status DO", "error");
        }
      } else {
        alert(globalScaffoldKey.currentContext!, 0,
            "Gagal menghubungi server (${response.statusCode})", "error");
      }
    } catch (e) {
      alert(globalScaffoldKey.currentContext!, 0, "Terjadi kesalahan: $e",
          "error");
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingStatusMixer = false;
        });
      } else {
        _isUpdatingStatusMixer = false;
      }
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
    }
  }

  Future<void> _handleScanQrLogkarMixer(dynamic item) async {
    try {
      sharedPreferences ??= await SharedPreferences.getInstance();
      final String doNumber = (item != null && item['do_number'] != null)
          ? item['do_number'].toString().trim()
          : '';

      final String statusDoMixer =
          (item != null && item['status_do_mixer'] != null)
              ? item['status_do_mixer'].toString().trim().toUpperCase()
              : '';

      final String drvid =
          (item != null && (item['driver_id'] ?? item['drvid']) != null)
              ? (item['driver_id'] ?? item['drvid']).toString().trim()
              : (sharedPreferences!.getString("drvid") ?? '').trim();

      final String vhcid =
          (item != null && (item['vehicle_id'] ?? item['vhcid']) != null)
              ? (item['vehicle_id'] ?? item['vhcid']).toString().trim()
              : (sharedPreferences!.getString("vhcid") ?? vhcnopol).trim();

      // Validasi IMEI driver
      EasyLoading.show(status: 'Memvalidasi perangkat...');
      bool isImeiValid = await _checkImeiDriver(drvid);
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      if (!isImeiValid) {
        return;
      }

      // 1. Cek dulu ke database tblbuJ_MIX via check_scan_qr_logkar.jsp
      // Query: select bujnbr, dlocustdonbr, bujstatus, drvid, vhcid from tblbuJ_MIX
      // where dlocustdonbr LIKE ? and bujstatus like 'ONGOING' and OUTLOADING is null
      EasyLoading.show(status: 'Memeriksa status DO...');
      final checkUri = Uri.parse(
              '${GlobalData.baseUrl}api/do_mixer/check_scan_qr_logkar.jsp')
          .replace(queryParameters: {
        'do_number': doNumber.isNotEmpty ? doNumber : 'STANDBY',
        'drvid': drvid,
        'vhcid': vhcid,
      });

      final checkResponse =
          await http.get(checkUri, headers: {'Accept': 'application/json'});
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      if (!mounted) return;

      if (checkResponse.statusCode != 200) {
        alert(globalScaffoldKey.currentContext ?? context, 0,
            'Gagal menghubungi server (${checkResponse.statusCode})', 'error');
        return;
      }

      final checkResult = json.decode(checkResponse.body);
      final bool isAllowed = checkResult['allowed'] == true;
      final String message = checkResult['message']?.toString() ?? '';

      if (!isAllowed) {
        alert(
          globalScaffoldKey.currentContext ?? context,
          0,
          message.isNotEmpty
              ? message
              : 'DO tidak memenuhi syarat untuk Scan QR Logkar (status bukan ONGOING atau OUTLOADING sudah terisi).',
          'error',
        );
        return;
      }

      // 2. Jika ada maka lanjut scan ("kalau ada maka lanjut SCAN nya")
      final String? qrData = await openQrScanner(context);
      if (!mounted) return;
      if (qrData == null || qrData.trim().isEmpty) {
        alert(globalScaffoldKey.currentContext ?? context, 0,
            'Scan QR Logkar dibatalkan', 'warning');
        return;
      }

      EasyLoading.show(status: 'Check-in Motive TM (Logkar)...');
      final gpsResult = await GpsSecurityChecker.checkGpsSecurity();
      final lat = (gpsResult['latitude'] ?? 0).toString();
      final lon = (gpsResult['longitude'] ?? 0).toString();
      final phone = sharedPreferences!.getString('phone') ?? '';

      final result = await LogkarApiService.checkInMotiveTm(
        driverPhone: phone,
        qrData: qrData.trim(),
        latitude: lat,
        longitude: lon,
      );
      if (!mounted) return;

      if (!result.ok) {
        if (EasyLoading.isShow) EasyLoading.dismiss();
        alert(
          globalScaffoldKey.currentContext ?? context,
          0,
          result.message.isNotEmpty
              ? result.message
              : 'Gagal check-in Motive TM',
          'error',
        );
        return;
      }

      // Kirim posisi jika berhasil dan no_do ada
      if (doNumber.isNotEmpty) {
        try {
          final apiLokar = sharedPreferences!.getString("api_lokar") ?? '';
          final lokarClientId =
              sharedPreferences!.getString("lokar_client_id") ?? '';
          final lokarApiToken =
              sharedPreferences!.getString("lokar_api_token") ?? '';

          await _sendLokarOrderPosition(
            apiLokar: apiLokar,
            clientId: lokarClientId,
            apiToken: lokarApiToken,
            no_do: doNumber,
            latitude: lat,
            longitude: lon,
          );
        } catch (e) {
          print('Send lokar position error: $e');
        }
      }

      if (EasyLoading.isShow) EasyLoading.dismiss();
      showDialog(
        context: globalScaffoldKey.currentContext ?? context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Success'),
          content: const Text('Check-in Motive TM (Logkar) berhasil!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (EasyLoading.isShow) EasyLoading.dismiss();
      alert(globalScaffoldKey.currentContext ?? context, 0,
          'Terjadi kesalahan: $e', 'error');
    }
  }

  void _viewHistory(dynamic item) async {
    print(item['do_number']);
    print(item['tgl_do']);
    print(item['time_do']);
    print(item['nopol']);
    print(item['vehicle_id']);
    var tgl_do = item['tgl_do'] + " " + item['time_do'];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("do_maps",
        item['do_number'] != null ? item['do_number'].toString() : "");
    prefs.setString("do_tgl_do", tgl_do);
    prefs.setString("do_nopol",
        item['vehicle_id'] != null ? item['vehicle_id'].toString() : "");
    prefs.setString(
        "do_origin", item['origin'] != null ? item['origin'].toString() : "");
    prefs.setString("do_destination",
        item['destination'] != null ? item['destination'].toString() : "");
    prefs.setString("do_vehicle_id",
        item['vehicle_id'] != null ? item['vehicle_id'].toString() : "");
    prefs.setString("do_driver_nm",
        item['driver_nm'] != null ? item['driver_nm'].toString() : "");
    prefs.setString("do_nopol_plate",
        item['nopol'] != null ? item['nopol'].toString() : "");
    prefs.setString("do_cpy_name",
        item['cpy_name'] != null ? item['cpy_name'].toString() : "");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MapHistory()),
    );
  }

  void _viewHistoryMixer(dynamic item) async {
    // print(item['do_number']);
    // print(item['tgl_do']);
    // print(item['time_do']);
    // print(item['nopol']);
    // print(item['vehicle_id']);
    print(item);
    var tgl_do = item['tgl_do'] + " " + item['time_do'];
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("do_maps", item['do_number']);
    prefs.setString("do_tgl_do", tgl_do);
    prefs.setString("do_nopol", item['vehicle_id']);
    prefs.setString("do_origin", item['origin']);
    prefs.setString("do_destination", item['destination']);
    prefs.setString("do_vehicle_id", item['vehicle_id']);
    prefs.setString("do_driver_nm", item['driver_nm']);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MapHistoryMixer()),
    );
  }

  void _handleMenuTap(AnpService anpService) async {
    // Validasi mode developer Android sebelum akses menu
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }

    // ✅ ADDED: Handle menu "More"
    if (anpService.idKey == 999) {
      _showMoreMenuModal();
      return;
    }

    // Daftar dari API adalah sumber akses menu. Jangan membuka item yang tidak
    // ada pada konfigurasi aktif yang terakhir diterima dari server.
    final allowedByServer = _anpServiceList.any((menu) =>
        menu.fromServerMenu && menu.idKey == anpService.idKey);
    if (!allowedByServer) {
      _showAlert(globalScaffoldKey.currentContext ?? context, 0,
          "Menu tidak tersedia untuk akun ini", "error");
      return;
    }

    // âœ… Original menu handling logic remains the same

    final isAdminQueue = username.trim().toUpperCase() == 'ADMIN' &&
        anpService.title?.trim().toUpperCase() == 'ANTRIAN';
    if (isAdminQueue || (anpService.idKey == 5 && loginname == 'DRIVER')) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("page_antrian", "NOBUJNUMBER");
      await prefs.setString("p2h_antrian", "true");
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => FrmCreateAntrianNewDriver()),
      );
      return;
    }

    if (anpService.idKey == 1) {
      print("MAPS ${loginname}");
      //return;
      if (loginname == "DRIVER") {
        EasyLoading.show();
        //var tokenAuth =GlobalData.token_vts;// new GenerateTokenAuth();
        // var _tokens = await tokenAuth.GetTokenEasyGo("easygo".toString(), pr);
        // print("ðŸ” Token result driver: ${_tokens}");
        // print("ðŸ” Token length: ${_tokens?.length}");
        // print("ðŸ” Token type: ${_tokens.runtimeType}");
        var _tokens = GlobalData.token_vts;
        if (_tokens != "" && _tokens != null) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString("page", "dashboard");
          prefs.setString("tokeneasygo", _tokens);
          prefs.setString("is_driver", "true");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LiveMaps(is_driver: 'true'),
            ),
          );
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0,
              "Terjadi kesalahan server", "error");
        }
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages.where((x) =>
                x == "MT" || x == "OP" || x == "OK" || x == "OT" || x == "UA");
        if (isOK != null || allowedByServer) {
          print('IS OK ${isOK}');
          if (allowedByServer || (isOK?.length ?? 0) > 0 ||
              loginname == "MECHANIC" ||
              loginname == "DRIVER" ||
              loginname == "DISPATCHER") {
            print('Login maps ${loginname}');
            if (!EasyLoading.isShow) {
              EasyLoading.show();
            }
            //var tokenAuth = new GenerateTokenAuth();
            var _tokens = GlobalData.token_vts;
            // await tokenAuth.GetTokenEasyGo("easygo".toString(), pr);
            // print("ðŸ” Token result: ${_tokens}");
            // print("ðŸ” Token length: ${_tokens?.length}");
            // print("ðŸ” Token type: ${_tokens.runtimeType}");
            if (_tokens != "" && _tokens != null) {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.setString("page", "dashboard");
              prefs.setString("tokeneasygo", _tokens);
              prefs.setString("is_driver", "false");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LiveMaps(is_driver: 'false')),
              );
            } else {
              _showAlert(globalScaffoldKey.currentContext!, 0,
                  "Terjadi kesalahan server", "error");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LiveMaps(is_driver: 'true')),
              );
            }
          } else {
            _showAlert(globalScaffoldKey.currentContext!, 0,
                "Anda tidak punya akses", "error");
          }
        } else {
          alert(globalScaffoldKey.currentContext!, 0, "Dont Have Access",
              "error");
        }
      }
    } else if (anpService.idKey == 2) {
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        if (loginname == "DRIVER") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ViewListDo()),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ViewListDoOpr()),
          );
        }
      });
    } else if (anpService.idKey == 4) {
      if (loginname == "DRIVER") {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ViewListRitase()),
          );
        });
      } else {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ViewListDoOpr()),
          );
        });
      }
    } else if (anpService.idKey == 7) {
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ViewListPelanggaran()),
        );
      });
    } else if (anpService.idKey == 22) {
      if (allowedByServer || loginname != "DRIVER") {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmPlayBack()),
          );
        });
      }
    } else if (anpService.idKey == 6) {
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PieChartSample2()),
        );
      });
    } else if (anpService.idKey == 5) {
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages
              .where((x) => x == "HR" || x == "HD" || x == "UA");
      if (isOK != null || allowedByServer) {
        if (allowedByServer || (isOK?.length ?? 0) > 0) {
          showDialog(
            context: context,
            builder: (context) => new AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              title: new Text('Information'),
              content: new Text("Gunakan maps untuk pencarian lokasi ?"),
              actions: <Widget>[
                new ElevatedButton.icon(
                  icon: Icon(Icons.close, color: Colors.white, size: 20.0),
                  label: Text("No"),
                  onPressed: () async {
                    Navigator.of(context).pop(false);
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    prefs.setBool("is_edit", false);
                    prefs.setString("driver_id", "");
                    prefs.setString("lat_lon", "");
                    prefs.setString("p2h_antrian", "true");
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RegisterNewDriver()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor: Colors.deepOrange,
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      textStyle: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
                new ElevatedButton.icon(
                  icon: Icon(Icons.save, color: Colors.white, size: 20.0),
                  label: Text("Yes"),
                  onPressed: () async {
                    Navigator.of(context).pop(false);
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    prefs.setBool("is_edit", false);
                    prefs.setString("driver_id", "");
                    prefs.setString("lat_lon", "");
                    EasyLoading.show();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => MapAddress()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      elevation: 0.0,
                      backgroundColor:
                          primaryOrange, // âœ… UPDATED: Orange theme
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      textStyle: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0,
              "Anda tidak punya akses", "error");
        }
      } else {
        final ctx = globalScaffoldKey.currentContext!;
        if (ctx != null) {
          await showDialog(
            context: ctx,
            builder: (context) => new AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              title: new Text('Information'),
              content: new Text("Acces Menu For Operasional"),
              actions: <Widget>[
                new TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop(true);
                  },
                  child: new Text('Ok'),
                ),
              ],
            ),
          );
        }
      }
    } else if (anpService.idKey == 3) {
      if (loginname == "DRIVER") {
        GetVhcidDo();
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString("p2h_antrian", "false");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmSetKmByDriver()),
          );
        });
      } else {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ViewListDoOpr()),
          );
        });
      }
    } else if (anpService.idKey == 8) {
      if (loginname == "DRIVER" && !allowedByServer) {
        print('Only DISPATCHER');
      } else {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DetailMenu()),
          );
        });
      }
    } else if (anpService.idKey == 23) {
      if (allowedByServer || username == "ADMIN" ||
          username == "NURIZKI" ||
          ismixer == "true" ||
          getAkses("OP")) {
        print('test p2h');
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          globals.inspeksi_name = "new_inspeksi";
          globals.p2hVhcDriver = "";
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ListDriverInspeksiV2()),
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 24) {
      if (allowedByServer || loginname != "DRIVER") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          globals.inspeksi_name = "new_inspeksi_mc";
          if (loginname == "MECHANIC") {
            globals.p2hVhcMekanik = "yes";
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => DailyMekanikCheckScreenP2H()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ListMekanikInspeksiV2()),
            );
          }
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 25) {
      if (allowedByServer || loginname != "DRIVER") {
        final hasAksesPO = globals.akses_pages != null &&
            globals.akses_pages.where((x) => x == "PO").isNotEmpty;
        if (allowedByServer || hasAksesPO || username == "ADMIN") {
          //if ((hasAksesPO && username == "ADMIN") || (hasAksesPO && username == "ADMIN")) {
          if (!EasyLoading.isShow) {
            EasyLoading.show();
          }
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => PoHeaderPage()),
            );
          });
        }
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 36) {
      if (allowedByServer || loginname != "DRIVER") {
        final hasAksesPB = globals.akses_pages != null &&
            globals.akses_pages.where((x) => x == "IR").isNotEmpty;
        if (allowedByServer || hasAksesPB || username == "ADMIN") {
          if (!EasyLoading.isShow) {
            EasyLoading.show();
          }
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => PbHeaderPage()),
            );
          });
        }
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 27) {
      final String curLogin = (loginname ?? '').trim().toUpperCase();
      if (curLogin == "DRIVER" && !allowedByServer) {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses ke menu Foreman", "error");
        return;
      }
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages.where((x) => x == "IN");
      if (allowedByServer || (isOK != null && isOK.length > 0) ||
          username == "ADMIN" ||
          isMenuForeman == true) {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ViewListWoMcByForeMan()),
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
      // if (username == "ADMIN" || isMenuForeman == true) {
      //   if (!EasyLoading.isShow) {
      //     EasyLoading.show();
      //   }
      //   Timer(Duration(seconds: 1), () {
      //     Navigator.pushReplacement(
      //       context,
      //       MaterialPageRoute(builder: (context) => ViewListWoMcByForeMan()),
      //     );
      //   });
      // } else {
      //   _showAlert(globalScaffoldKey.currentContext!, 0, "Anda tidak punya akses",
      //       "error");
      // }
    } else if (anpService.idKey == 28) {
      if (allowedByServer || username != "DRIVER") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages
                .where((x) => (x == "HD" || username == "ADMIN"));
        if (allowedByServer || (isOK?.length ?? 0) > 0) {
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      FrmApprovalReqDriver()), //ApprovedDriverRequest
            );
          });
        }
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 29) {
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages.where((x) => x == "HD");
      if (allowedByServer || (isOK != null && isOK.length > 0) || username == "ADMIN") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => ApvRewards()), //ApprovedDriverRequest
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 30) {
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages.where((x) => x == "MK");
      if (allowedByServer || (isOK != null && isOK.length > 0) || username == "ADMIN") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    ListOpenDOCemindo()), //ApprovedDriverRequest
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 33) {
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages.where((x) => x == "MK");
      if (allowedByServer || (isOK != null && isOK.length > 0) || username == "ADMIN") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => ListOpenDoNC()), //ApprovedDriverRequest
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 9) {
      if (allowedByServer || username == "ADMIN" || loginname == "DRIVER" || ismixer == "true") {
        final ctx = globalScaffoldKey.currentContext!;
        if (ctx != null) {
          showDialog(
            context: ctx,
            builder: (BuildContext context) {
              return Center(child: CircularProgressIndicator());
            },
          );
        }
        Timer(Duration(seconds: 1), () {
          globals.inspeksi_name = "";
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ListDriverInspeksi()),
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 11) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmRequestMovingUnits()),
          );
        });
      }
    } else if (anpService.idKey == 12) {
      // Menu SR (ID 12) sudah divalidasi oleh list-user-menus di atas.
      // ROLE_ACCESS dari pengaturan web adalah sumber akses tunggal.
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmServiceRequestOprPM()),
        );
      });
    } else if (anpService.idKey == 13) {
      // Route SR TMS tersedia hanya bila ID 13 dikirim API menu.
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => FrmServiceRequestTms()),
        );
      });
    } else if (anpService.idKey == 40) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages
                .where((x) => x == "ST" || username == "ADMIN");
        if (isOK != null || allowedByServer) {
          if (allowedByServer || (isOK?.length ?? 0) > 0) {
            EasyLoading.show();
            Timer(Duration(seconds: 1), () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const FrmAppItem()),
              );
            });
          } else {
            _showAlert(globalScaffoldKey.currentContext!, 0,
                "Access Not Allowed", "error");
          }
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
              "error");
        }
      }
    } else if (anpService.idKey == 31) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages
                .where((x) => x == "TY" || username == "ADMIN");
        if (isOK != null || allowedByServer) {
          if (allowedByServer || (isOK?.length ?? 0) > 0) {
            EasyLoading.show();
            sharedPreferences = await SharedPreferences.getInstance();
            String drvid = sharedPreferences!.getString("drvid") ?? '';
            sharedPreferences!.setString("tire_vhttype", "");
            sharedPreferences!.setString("tire_drvid", "");
            sharedPreferences!.setString("tire_vhcid", "");
            await DatabaseHelper.instance.deleteItemLogsAll();
            Timer(Duration(seconds: 1), () {
              //
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => FrmServiceTire()), //
              );
            });
          } else {
            _showAlert(globalScaffoldKey.currentContext!, 0,
                "Access Not Allowed", "error");
          }
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
              "error");
        }
      }
    } else if (anpService.idKey == 14) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages.where((x) =>
                x == "IN" || x == "IR" || x == "UA" || username == "ADMIN");
        if (isOK != null || allowedByServer) {
          if (allowedByServer || (isOK?.length ?? 0) > 0) {
            EasyLoading.show();
            Timer(Duration(seconds: 1), () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => ListInventoryTransNew(
                          tabName: '',
                        )),
              );
            });
          } else {
            _showAlert(globalScaffoldKey.currentContext!, 0,
                "Access Not Allowed", "error");
          }
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
              "error");
        }
      }
    } else if (anpService.idKey == 15) {
      // DRIVER + status_karyawan DRIVER → FrmAttendanceDriver
      // status_karyawan KARYAWAN (selain itu) → FrmAttendance
      sharedPreferences ??= await SharedPreferences.getInstance();
      login_type = sharedPreferences!.getString('login_type') ?? login_type;
      if (loginname == "DRIVER" && _normalizedStatusKaryawan() == "DRIVER") {
        if (_isStatusUnitOngoing()) {
          debugPrint(
              'DRIVER status_unit ONGOING ($status_unit) -> absensi tanpa scan QR');
          await _goToAttendanceDriverIfSimValid(requireAttendanceQr: false);
        } else {
          final requireQr = await _shouldRequireAttendanceQr();
          await _goToAttendanceDriverIfSimValid(requireAttendanceQr: requireQr);
        }
      } else {
        // if (await SimPhoneGuard.blockIfPhoneInvalid(context)) {
        //   return;
        // }
        await _openKaryawanAttendance();
      }
    } else if (anpService.idKey == 16) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages.where((x) => x == "OP" || x == "TI");
        if (isOK != null || allowedByServer) {
          EasyLoading.show();
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => FrmAsset()),
            );
          });
        }
      }
    } else if (anpService.idKey == 17) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages
                .where((x) => x == "OP" || x == "IN" || x == "IR");
        if (isOK != null || allowedByServer) {
          EasyLoading.show();
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => FrmWareHouseOpName()),
            );
          });
        }
      }
    } else if (anpService.idKey == 34) {
      final hasAccess = _hasMenuAccessFromWeb(
        anpService,
        fallbackCheck: () =>
            loginname.trim().toUpperCase() != "DRIVER" &&
            (_isAdminUser || getAkses("ST")),
      );
      if (allowedByServer || hasAccess) {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          if (!mounted) return;
          if (EasyLoading.isShow) EasyLoading.dismiss();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ListApprovalOpname()),
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext ?? context, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 18) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages
                .where((x) => x == "OP" || username == 'ADMIN');
        if (isOK != null || allowedByServer) {
          EasyLoading.show();
          Timer(Duration(seconds: 1), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => FrmCHK()),
            );
          });
        }
      }
    } else if (anpService.idKey == 19) {
      print('loginname ${loginname}');
      if (allowedByServer || loginname == "DRIVER") {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmStoring()), //
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      }
    } else if (anpService.idKey == 20) {
      if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
          redirectToDashboard: false)) {
        return;
      }
      if (await VpnGuard.blockIfVpnDetected(context, popOnDismiss: false)) {
        return;
      }
      // Absen ADV: Conditional Routing berdasarkan role / login_type
      sharedPreferences ??= await SharedPreferences.getInstance();
      final currentLoginType =
          (sharedPreferences!.getString('login_type') ?? login_type)
              .toLowerCase()
              .trim();
      final isDriver =
          currentLoginType == 'driver' || loginname.toUpperCase() == 'DRIVER';

      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
        if (isDriver) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const FrmAttendanceAdvanceDriver(),
              settings: const RouteSettings(name: '/attendance/advance-driver'),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FrmAttendanceAdvance(),
              settings: const RouteSettings(name: '/attendance/advance'),
            ),
          );
        }
      });
    } else if (anpService.idKey == 21) {
      if (loginname == "DRIVER" && !allowedByServer) {
        alert(globalScaffoldKey.currentContext!, 0, "Access Not Allowed",
            "error");
      } else {
        EasyLoading.show();
        Timer(Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmNonTera()),
          );
        });
      }
    } else if (anpService.idKey == 32) {
      final hasAksesMk = globals.akses_pages != null &&
          globals.akses_pages.where((x) => x == "MK").isNotEmpty;
      if (allowedByServer || hasAksesMk || username == "ADMIN") {
        if (!EasyLoading.isShow) {
          EasyLoading.show();
        }
        Timer(Duration(seconds: 1), () {
          EasyLoading.dismiss();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => FrmMasterMenu()),
          );
        });
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 37) {
      var isOK = globals.akses_pages == null
          ? globals.akses_pages
          : globals.akses_pages.where((x) => x == "HD");
      if (allowedByServer || (isOK != null && isOK.length > 0) || username == "ADMIN") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ListApvFaceEnroll()),
        );
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 38) {
      if (allowedByServer || username == "ADMIN") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FrmTestScanLogkar()),
        );
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses", "error");
      }
    } else if (anpService.idKey == 35) {
      if (allowedByServer || _showAduanMenuItem()) {
        await _refreshAduanNotifCount();
        if (!mounted) {
          return;
        }
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => AduanMainPage()));
      } else {
        _showAlert(
            globalScaffoldKey.currentContext!, 0, "Akses ditolak", "error");
      }
    } else if (anpService.idKey == 39) {
      final bool isCsAdmin =
          username == "ADMIN" || getAkses("CS") || getAkses("OP");
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FrmSendLocationPoolDo(
            isCsAdmin: isCsAdmin,
            doList: data_list_do,
          ),
        ),
      );
    } else if (anpService.idKey == 42) {
      if (allowedByServer || username == "ADMIN" || getAkses("OP")) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ViewListDriverRate()),
        );
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Hanya Admin yang bisa membuka menu ini", "error");
      }
    } else if (anpService.idKey == 44 &&
        anpService.title?.trim().toUpperCase() == 'PAYMENT') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PaymentPage()),
      );
    } else if (anpService.idKey == 43 ||
        (anpService.title != null &&
            anpService.title!.trim().toUpperCase() == "HSE")) {
      final bool hasHseAccess = username == "ADMIN" ||
          getAkses("HS") || getAkses("HD") || getAkses("OP") || getAkses("OT");
      if (allowedByServer || hasHseAccess) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HseMainPage()),
        );
      } else {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Anda tidak punya akses ke menu HSE", "error");
      }
    } else {
      final ctx = globalScaffoldKey.currentContext!;
      if (ctx != null) {
        await showDialog(
          context: ctx,
          builder: (context) => new AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: new Text('Information'),
            content: new Text("ON Progress"),
            actions: <Widget>[
              new TextButton(
                // âœ… UPDATED: Use TextButton instead of FlatButton
                onPressed: () async {
                  Navigator.of(context).pop(true);
                },
                child: new Text('Ok'),
              ),
            ],
          ),
        );
      }
    }
  }

  void UpdateMenuBottom() async {
    print('UpdateMenuBottom called, selectedIndexBottom: $selectedIndexBottom, username: $username, loginname: $loginname');
    // Validasi mode developer Android sebelum akses menu bottom
    if (await DeveloperModeGuard.blockIfDeveloperModeEnabled(context,
        redirectToDashboard: false)) {
      return;
    }

    if (selectedIndexBottom == 0) {
      final String uName = (username ?? '').trim().toUpperCase();
      final String lName = (loginname ?? '').trim().toUpperCase();
      final List<dynamic> aksesList = globals.akses_pages ?? [];
      final bool hasOp =
          aksesList.any((x) => x.toString().trim().toUpperCase() == 'OP');

      final bool isAllowed = uName == 'ADMIN' ||
          lName == 'ADMIN' ||
          uName == 'MECHANIC' ||
          lName == 'MECHANIC' ||
          uName == 'DRIVER' ||
          lName == 'DRIVER' ||
          hasOp;

      if (!isAllowed) {
        alert(globalScaffoldKey.currentContext ?? context, 0,
            "Anda tidak memiliki akses ke Menu Storing", "warning");
        return;
      }

      EasyLoading.show();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ViewListStoring()),
      ).then((_) {
        if (EasyLoading.isShow) {
          EasyLoading.dismiss();
        }
      });
      return;
    }
    if (selectedIndexBottom == 1) {
      if (loginname == "DRIVER") {
        EasyLoading.show();
        // var tokenAuth = new GenerateTokenAuth();
        // var _tokens = await tokenAuth.GetTokenEasyGo("easygo".toString(), pr);
        var _tokens = GlobalData.token_vts;
        if (_tokens != "" && _tokens != null) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString("page", "dashboard");
          prefs.setString("tokeneasygo", _tokens);
          prefs.setString("is_driver", "true");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => LiveMaps(is_driver: 'true')),
          );
        } else {
          _showAlert(globalScaffoldKey.currentContext!, 0,
              "Terjadi kesalahan server", "error");
        }
      } else {
        var isOK = globals.akses_pages == null
            ? globals.akses_pages
            : globals.akses_pages.where((x) =>
                x == "MT" || x == "OP" || x == "OK" || x == "OT" || x == "UA");
        if (isOK != null) {
          if (isOK.length > 0 ||
              loginname == "MECHANIC" ||
              username == 'ADMIN') {
            // var tokenAuth = new GenerateTokenAuth();
            // var _tokens =
            // await tokenAuth.GetTokenEasyGo("easygo".toString(), pr);
            var _tokens = GlobalData.token_vts;
            if (_tokens != "" && _tokens != null) {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.setString("page", "dashboard");
              prefs.setString("tokeneasygo", _tokens);
              prefs.setString("is_driver", "false");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LiveMaps(is_driver: 'false')),
              );
            } else {
              _showAlert(globalScaffoldKey.currentContext!, 0,
                  "Terjadi kesalahan server", "error");
            }
          } else {
            _showAlert(globalScaffoldKey.currentContext!, 0,
                "Anda tidak punya akses", "error");
          }
        } else {
          alert(globalScaffoldKey.currentContext!, 0, "Dont Have Access",
              "error");
        }
      }
    }
    if (selectedIndexBottom == 2) {
      EasyLoading.show();
      Timer(Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ViewProfileUser()),
        );
      });
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: "Scan your finger to authenticate",
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException catch (e) {
      print(e);
    }
    setState(() {
      authorized =
          authenticated ? "Authorized success" : "Failed to authenticate";
      print(authorized);
    });
    Timer(Duration(seconds: 1), () async {
      if (authorized == "Authorized success") {
        // if (await SimPhoneGuard.blockIfPhoneInvalid(context)) {
        //   return;
        // }
        if (!mounted) return;
        await _openKaryawanAttendance();
      } else {
        alert(
          globalScaffoldKey.currentContext!,
          0,
          "Authentication finger failed, silahkan kontak Administrator",
          "error",
        );
      }
    });
  }

  Future<void> _checkBiometric() async {
    bool canCheckBiometric = false;
    try {
      bool isBiometricSupported = await auth.isDeviceSupported();
      canCheckBiometric = await auth.canCheckBiometrics;
      if (!isBiometricSupported && !canCheckBiometric) {
        _showAlert(globalScaffoldKey.currentContext!, 0,
            "Device not supported finger", "error");
      } else {
        print(canCheckBiometric);
      }
    } on PlatformException catch (e) {
      print(e);
    }

    if (!mounted) return;
    setState(() {
      _canCheckBiometric = canCheckBiometric;
    });
  }

  bool get _isAdminUser {
    final u = username.trim().toUpperCase();
    final l = loginname.trim().toUpperCase();
    return u == 'ADMIN' || l == 'ADMIN' || u.startsWith('ADMIN');
  }

  bool getAkses(akses) {
    if (_isAdminUser) return true;
    var isAkses = false;
    var isOK = globals.akses_pages == null
        ? globals.akses_pages
        : globals.akses_pages.where((x) =>
            x.toString().trim().toUpperCase() ==
            akses.toString().trim().toUpperCase());
    if (isOK != null) {
      if (isOK.length > 0) {
        isAkses = true;
      }
    }
    return isAkses;
  }

  /// Validasi akses menu berdasarkan konfigurasi ROLE_ACCESS dari setting web.
  bool _hasMenuAccessFromWeb(
    AnpService anpService, {
    bool Function()? fallbackCheck,
  }) {
    if (_isAdminUser) return true;

    final rawRoleAccess = (anpService.roleAccess ?? '').trim();
    if (rawRoleAccess.isNotEmpty) {
      final allowedRoles = rawRoleAccess
          .split(',')
          .map((e) => e.trim().toUpperCase())
          .where((e) => e.isNotEmpty)
          .toSet();
      if (allowedRoles.contains('ALL')) return true;

      final upperLogin = loginname.trim().toUpperCase();
      if (upperLogin.isNotEmpty && allowedRoles.contains(upperLogin)) {
        return true;
      }
      if (ismixer == 'true' && allowedRoles.contains('MIXER')) {
        return true;
      }
      final isDriverUser = upperLogin == 'DRIVER';
      if (!isDriverUser && isMenuForeman && allowedRoles.contains('FOREMAN')) {
        return true;
      }
      if (!isDriverUser) {
        for (final role in allowedRoles) {
          if (getAkses(role)) return true;
        }
      }
      return false;
    }

    // Jika field role_access belum dikirim server, menu yang lolos filter
    // list-user-menus dari API sudah tervalidasi di database.
    if (anpService.fromServerMenu) {
      return true;
    }
    return fallbackCheck != null ? fallbackCheck() : false;
  }

  Future _getAvailableBiometric() async {
    List<BiometricType> availableBiometric = [];
    try {
      availableBiometric = await auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      print(e);
    }
    setState(() {
      _availableBiometric = availableBiometric;
    });
  }

  void _syncLogkarMixerTracking() async {
    sharedPreferences ??= await SharedPreferences.getInstance();
    final mixerLoginType =
        sharedPreferences!.getString('login_type') ?? login_type;
    if (mixerLoginType != 'MIXER' || !globals.isApiLokarRUN) {
      await LogkarPositionBackgroundService.stop();
      return;
    }
    await sharedPreferences!.setBool('is_api_lokar_run', globals.isApiLokarRUN);
    if (data_list_do.isNotEmpty) {
      final firstDo = data_list_do.first;
      final noDo = firstDo['do_number']?.toString() ?? '';
      final doStatus = (firstDo['status'] ?? firstDo['dostatus'] ?? '')
          .toString()
          .toUpperCase();
      // Jika status DO sudah selesai / 99 / OUTUNLOADING, jangan kirim posisi lagi
      if (doStatus == '99' ||
          doStatus == 'OUTUNLOADING' ||
          doStatus == 'SELESAI' ||
          doStatus == 'CLOSED') {
        await sharedPreferences!.remove('logkar_mixer_no_do');
        await LogkarPositionBackgroundService.stop();
        return;
      }
      if (noDo.isNotEmpty) {
        await sharedPreferences!.setString('logkar_mixer_no_do', noDo);
      }
    } else {
      await sharedPreferences!.remove('logkar_mixer_no_do');
      await LogkarPositionBackgroundService.stop();
      return;
    }
    await LogkarPositionBackgroundService.syncTrackingState();
  }

  bool _isFetchingListDo = false;

  void GetListDo() async {
    if (_isFetchingListDo) return;
    _isFetchingListDo = true;
    try {
      final JsonDecoder _decoder = new JsonDecoder();
      sharedPreferences = await SharedPreferences.getInstance();
      String drvid = sharedPreferences!.getString("drvid") ?? '';
      String vhcid = sharedPreferences!.getString("vhcid") ?? '';
      String _loginType = sharedPreferences!.getString("login_type") ?? '';
      var urlData = _loginType == "MIXER"
          ? "${GlobalData.baseUrlProd}api/do_mixer/list_do_driver_mixer.jsp?method=lookup-list-do-driver-v1&vhcid=${vhcid}&drvid=${drvid}"
          : "${GlobalData.baseUrlProd}api/do/list_do_driver.jsp?method=lookup-list-do-driver-v1&vhcid=${vhcid}&drvid=${drvid}";
      Uri myUri = Uri.parse(urlData);
      print(myUri.toString());
      var response =
          await http.get(myUri, headers: {"Accept": "application/json"});
      if (mounted) {
        setState(() {
          if (response.statusCode == 200) {
            data_list_do = json.decode(response.body);
            _syncLogkarMixerTracking();
          }
          print("data_list_do");
          print(data_list_do);
        });
      }
      if (_loginType == "MIXER" || login_type == "MIXER") {
        await _checkScanQrLogkarStandby(vhcid: vhcid, drvid: drvid);
      }
    } catch (e) {
      print(e);
    } finally {
      _isFetchingListDo = false;
    }
  }

  Future<void> _checkScanQrLogkarStandby({String? vhcid, String? drvid}) async {
    try {
      sharedPreferences ??= await SharedPreferences.getInstance();
      final effectiveDrv = (drvid != null && drvid.isNotEmpty)
          ? drvid
          : (sharedPreferences!.getString("drvid") ?? '');

      String resolveVhc() {
        for (final item in data) {
          if (item is Map && item['name'] == 'status_unit') {
            final n = (item['nopol'] ?? '').toString().trim();
            if (n.isNotEmpty && n.toLowerCase() != 'null' && n != '-') {
              return n;
            }
          }
        }
        final candidates = [
          vhcid,
          sharedPreferences?.getString("vhcid"),
          sharedPreferences?.getString("vhcid_units"),
          sharedPreferences?.getString("vhcidfromdo"),
          sharedPreferences?.getString("vhcid_last_antrian"),
          sharedPreferences?.getString("vhcid_mixer"),
          vhcid_units,
          vhcnopol,
        ];
        for (final c in candidates) {
          if (c != null &&
              c.trim().isNotEmpty &&
              c.trim().toLowerCase() != 'null' &&
              c.trim() != '-') {
            return c.trim();
          }
        }
        return '';
      }

      final effectiveVhc = resolveVhc();

      String effectiveDoNumber = '';
      if (data_list_do.isNotEmpty) {
        effectiveDoNumber =
            (data_list_do.first['do_number'] ?? '').toString().trim();
      }

      final checkParams = <String, String>{
        'do_number':
            effectiveDoNumber.isNotEmpty ? effectiveDoNumber : 'STANDBY',
        'drvid': effectiveDrv,
      };
      if (effectiveVhc.isNotEmpty) {
        checkParams['vhcid'] = effectiveVhc;
      }

      final checkUri = Uri.parse(
              '${GlobalData.baseUrl}api/do_mixer/check_scan_qr_logkar.jsp')
          .replace(queryParameters: checkParams);

      final checkResponse =
          await http.get(checkUri, headers: {'Accept': 'application/json'});
      if (checkResponse.statusCode == 200) {
        final res = jsonDecode(checkResponse.body);
        final bool isSuccess =
            res['status'] == 'success' || res['allowed'] == true;
        if (mounted) {
          setState(() {
            _canScanQrLogkarStandby = isSuccess;
            if (isSuccess && res['data'] is Map) {
              _scanQrLogkarStandbyData = Map<String, dynamic>.from(res['data']);
            } else {
              _scanQrLogkarStandbyData = null;
            }
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _canScanQrLogkarStandby = false;
            _scanQrLogkarStandbyData = null;
          });
        }
      }
    } catch (e) {
      print("Error _checkScanQrLogkarStandby: $e");
      if (mounted) {
        setState(() {
          _canScanQrLogkarStandby = false;
          _scanQrLogkarStandbyData = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustomTheme = _dashboardTheme == "custom";

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _onWillPop();
      },
      child: Scaffold(
        backgroundColor: _customBgUrl != null && _customBgUrl!.isNotEmpty
            ? Colors.transparent
            : paleOrange,
        key: globalScaffoldKey,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: _customBgUrl != null && _customBgUrl!.isNotEmpty
              ? BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(_customBgUrl!),
                    fit: BoxFit.cover,
                  ),
                )
              : BoxDecoration(color: paleOrange),
          child: isCustomTheme
              ? _buildCustomThemeBody()
              : _buildDefaultThemeBody(),
        ),
        bottomNavigationBar: isCustomTheme
            ? _buildCustomBottomNavigationBar()
            : _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildDefaultThemeBody() {
    return Column(
      children: [
        SizedBox(height: 25),
        _buildProfileHeader(), // Fixed Header

        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: 12),
                  _buildNotificationBanner(),
                  _buildMainContent(),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // =========================================================================
  // REDESIGN DASHBOARD ("dashboard_theme" == "custom")
  // Unified Orange Glassmorphism UI (ADMIN/KARYAWAN vs DRIVER)
  // Fully Connected Interactive Modules
  // =========================================================================

  Widget _buildCustomThemeBody() {
    final bool isDriver = (loginname == 'DRIVER');
    final bool isMixer = isDriver && (login_type == 'MIXER');

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Notification Banner
              if (_notifications.isNotEmpty) ...[
                _buildNotificationBanner(),
                const SizedBox(height: 12),
              ],

              // 2. Profile Header (Safety Orange Gradient + Glassmorphism)
              if (isDriver)
                _buildDriverHeaderCustom(isMixer: isMixer)
              else
                _buildAdminHeaderCustom(),

              const SizedBox(height: 14),

              // 3. Hero Card: Active Trip (Driver) vs KPI Summary (Admin/Staff)
              if (isDriver)
                _buildDriverActiveTripHeroCustom(isMixer: isMixer)
              else
                _buildAdminKpiHeroCustom(),

              const SizedBox(height: 14),

              // 4. Bento Grid Menu Modules (Frosted Glass Cards)
              _buildBentoMenuGridCustom(isDriver: isDriver),

              const SizedBox(height: 14),

              // 5. Informasi Kehadiran / Dokumen Armada
              if (isDriver)
                _buildDriverDocumentHealthCustom()
              else
                _buildAdminAttendanceOverviewCustom(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverHeaderCustom({required bool isMixer}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6600), Color(0xFFFF8A50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6600).withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar: Tap opens Profile
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ViewProfileUser()),
              );
            },
            child: Stack(
              children: [
                _buildUserAvatar(size: 52, radius: 26),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E676),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ViewProfileUser()),
                    );
                  },
                  child: Text(
                    firstName.isNotEmpty ? firstName : 'Driver DMS',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 3),
                // Unit / Nopol Chip: Tap opens Vehicle / Status Unit Photos
                GestureDetector(
                  onTap: () =>
                      _navigateToPhotoUnits("STATUS_UNIT", vhcid_units),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isMixer
                              ? Icons.rotate_right_rounded
                              : Icons.local_shipping_outlined,
                          color: Colors.white,
                          size: 11,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isMixer
                              ? 'Driver Ready-Mix'
                              : (vhcnopol.isNotEmpty
                                  ? vhcnopol
                                  : 'Driver Tronton'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.camera_alt_outlined,
                            color: Colors.white70, size: 10),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // Rating row: Tap opens Rating Dialog
                GestureDetector(
                  onTap: _showDriverRatingDialog,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 1; i <= 5; i++)
                        Icon(
                          (_driverTotalRate > 0 && i <= _driverStarCount)
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFFFD700),
                          size: 14,
                        ),
                      const SizedBox(width: 4),
                      Text(
                        _driverAvgRate > 0
                            ? '${_driverAvgRate.toStringAsFixed(1)} (${_driverTotalRate})'
                            : '5.0',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Points pill: Tap opens Reward Exchange
              GestureDetector(
                onTap: () async {
                  final prefs = sharedPreferences ??
                      await SharedPreferences.getInstance();
                  final drvid = prefs.getString('drvid') ?? '';
                  final name = prefs.getString('name') ?? '';
                  final locid = prefs.getString('locid') ?? '';
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RewardTabsPage(
                        driverPoints: points,
                        driverId: drvid,
                        createdBy: name,
                        locId: locid,
                      ),
                    ),
                  ).then((_) {
                    fetchPoints();
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on_rounded,
                          size: 14, color: Color(0xFFFF8A50)),
                      const SizedBox(width: 4),
                      Text(
                        '$points Pts',
                        style: const TextStyle(
                          color: Color(0xFFE65100),
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Notification Bell: Tap opens Aduan
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AduanMainPage()),
                  );
                },
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    if (_aduanNotifCount > 0)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF1744),
                            shape: BoxShape.circle,
                          ),
                          constraints:
                              const BoxConstraints(minWidth: 14, minHeight: 14),
                          child: Text(
                            '$_aduanNotifCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdminHeaderCustom() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6600), Color(0xFFFF8533)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6600).withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar: Tap opens Profile
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ViewProfileUser()),
                  );
                },
                child: Stack(
                  children: [
                    _buildUserAvatar(
                      size: 48,
                      radius: 24,
                      fallbackIcon: Icons.manage_accounts_rounded,
                    ),
                    Positioned(
                      bottom: 1,
                      right: 1,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: const Color(0xFF00E676),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat Datang,',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ViewProfileUser()),
                        );
                      },
                      child: Text(
                        firstName.isNotEmpty ? firstName : 'Administrator',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  username == 'ADMIN'
                      ? 'ADMIN'
                      : (loginname.isNotEmpty ? loginname : 'STAFF'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Bell icon: Tap opens Aduan
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AduanMainPage()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Quick Search bar: Fully Functional
          GestureDetector(
            onTap: _showQuickSearchModal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: Colors.white.withOpacity(0.4), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pencarian Cepat: No DO, Nopol, Driver...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white70, size: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverActiveTripHeroCustom({required bool isMixer}) {
    final bool hasActiveTrip = data_list_do.isNotEmpty;

    if (hasActiveTrip) {
      final item = data_list_do.first;
      final String doNumber = item['do_number']?.toString() ?? '-';
      final String origin = item['origin']?.toString() ?? 'Lokasi Asal';
      final String destination =
          item['destination']?.toString() ?? 'Lokasi Tujuan';
      final String vehicleId = item['vehicle_id']?.toString() ??
          (vhcnopol.isNotEmpty ? vhcnopol : '-');
      final String statusMixer = item['status_do_mixer']?.toString() ?? '';
      final String statusMixerUpper = statusMixer.trim().toUpperCase();
      final bool isOutpoolDone = statusMixerUpper == 'INCUSTOMER' ||
          statusMixerUpper == 'INUNLOADING' ||
          statusMixerUpper == 'OUTUNLOADING' ||
          statusMixerUpper == 'CLOSE';
      final bool canShowScanQr =
          isMixer && _canScanQrLogkarStandby && !isOutpoolDone;
      final bool isTerimaDo = item['incustomer']?.toString() == "1";

      final String actionLabel = isMixer
          ? (item['status_do_mixer'].toString() == "INLOADING"
              ? "INLOADING"
              : item['status_do_mixer'].toString() == "OUTLOADING"
                  ? "OUTLOADING"
                  : item['status_do_mixer'].toString() == "OUTPOOL"
                      ? "OUTPOOL"
                      : item['status_do_mixer'].toString() == "INCUSTOMER"
                          ? "INCUSTOMER"
                          : item['status_do_mixer'].toString() == "INUNLOADING"
                              ? "INUNLOADING"
                              : item['status_do_mixer'].toString() ==
                                      "OUTUNLOADING"
                                  ? "OUTUNLOADING"
                                  : "CLOSE DO")
          : (isTerimaDo ? "TERIMA DO" : "UPDATE STATUS / CLOSE DO");

      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.88),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: Colors.white.withOpacity(0.95), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.radio_button_checked,
                              size: 11, color: Color(0xFF2E7D32)),
                          SizedBox(width: 4),
                          Text(
                            'DELIVERY ORDER AKTIF',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      doNumber,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 2),
                        const Icon(Icons.circle,
                            size: 10, color: Color(0xFFFF6600)),
                        Container(
                          width: 1.5,
                          height: 26,
                          color: Colors.grey.shade300,
                        ),
                        const Icon(Icons.location_on_rounded,
                            size: 12, color: Color(0xFF2E7D32)),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            origin,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            destination,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3EB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.local_shipping_outlined,
                              size: 16, color: Color(0xFFE65100)),
                          const SizedBox(width: 6),
                          Text(
                            vehicleId,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                      if (isMixer && statusMixer.isNotEmpty)
                        Text(
                          statusMixer,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        )
                      else
                        Text(
                          'Ritase Terjadwal',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade700,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Dua tombol aksi: Action DO & View History/Tracking
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (isMixer && _isUpdatingStatusMixer)
                                ? Colors.grey
                                : const Color(0xFFFF6600),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: (isMixer && _isUpdatingStatusMixer)
                              ? null
                              : () {
                                  if (isMixer) {
                                    _handleScheduleActionMixer(item);
                                  } else {
                                    _handleScheduleAction(item);
                                  }
                                },
                          child: (isMixer && _isUpdatingStatusMixer)
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.navigation_rounded,
                                        color: Colors.white, size: 16),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        actionLabel,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.3,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFF2E7D32), width: 1.2),
                            backgroundColor: const Color(0xFFE8F5E9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () {
                            if (isMixer) {
                              _viewHistoryMixer(item);
                            } else {
                              _viewHistory(item);
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.history_rounded,
                                  color: Color(0xFF2E7D32), size: 16),
                              SizedBox(width: 4),
                              Text(
                                "History",
                                style: TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (canShowScanQr) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E88E5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 1,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => _handleScanQrLogkarMixer(item),
                      icon: const Icon(Icons.qr_code_scanner,
                          color: Colors.white, size: 16),
                      label: const Text(
                        'SCAN QR LOGKAR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
                // Jika ada lebih dari 1 DO terjadwal
                if (data_list_do.length > 1) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _showAllScheduledDoModal(isMixer: isMixer),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.format_list_bulleted_rounded,
                              size: 14, color: Colors.grey.shade700),
                          const SizedBox(width: 6),
                          Text(
                            'Lihat Semua Jadwal (${data_list_do.length} Pengiriman)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded,
                              size: 16, color: Colors.grey.shade600),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // Standby Hero Card: Tap opens Unit Inspection
    return GestureDetector(
      onTap: () => _navigateToPhotoUnits("STATUS_UNIT", vhcid_units),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.86),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: Colors.white.withOpacity(0.9), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    color: Color(0xFFFF6600),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Text(
                            'STATUS ARMADA: STANDBY',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              letterSpacing: 0.3,
                            ),
                          ),
                          Spacer(),
                          Icon(Icons.camera_alt_outlined,
                              size: 14, color: Color(0xFF2E7D32)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Unit: ${vhcnopol.isNotEmpty ? (vhcnopol == 'null' || vhcnopol == null ? '-' : vhcnopol) : '-'} | Odo: ${vhckm.isNotEmpty ? '${vhckm == null || vhckm == 'null' ? 0 : vhckm} KM' : '-'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Siap menerima penugasan DO. Tap untuk cek/foto unit.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (isMixer && _canScanQrLogkarStandby) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 38,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E88E5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 1,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onPressed: () => _handleScanQrLogkarMixer(
                              _scanQrLogkarStandbyData ?? {},
                            ),
                            icon: const Icon(Icons.qr_code_scanner,
                                color: Colors.white, size: 16),
                            label: const Text(
                              'SCAN QR LOGKAR',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminKpiHeroCustom() {
    final fleetCount = data.isNotEmpty ? '${data.length}' : '84';
    final doCount = data_list_do.isNotEmpty ? '${data_list_do.length}' : '142';
    final storingDigits = storing.replaceAll(RegExp(r'[^0-9]'), '').trim();
    final storingValue = countNotif > 0
        ? '$countNotif'
        : (storingDigits.isNotEmpty ? storingDigits : '0');
    final hadirDigits = hadir.replaceAll(RegExp(r'[^0-9]'), '').trim();
    final hadirValue = hadirDigits.isNotEmpty ? hadirDigits : '0';

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.86),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withOpacity(0.9), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.query_stats_rounded,
                          size: 16, color: Color(0xFFFF6600)),
                      SizedBox(width: 6),
                      Text(
                        'Ringkasan Operasional Hari Ini',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'LIVE SYSTEM',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiMiniCard(
                      icon: Icons.local_shipping_rounded,
                      iconColor: const Color(0xFFFF6600),
                      bgColor: const Color(0xFFFFF3EB),
                      value: fleetCount,
                      unit: 'Units',
                      label: 'Active Fleet',
                      onTap: () => _handleMenuTap(const AnpService(
                        idKey: 1,
                        title: 'Maps',
                        image: Icons.map,
                        color: primaryOrange,
                      )),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiMiniCard(
                      icon: Icons.assignment_turned_in_rounded,
                      iconColor: const Color(0xFF2E7D32),
                      bgColor: const Color(0xFFE8F5E9),
                      value: doCount,
                      unit: 'DO',
                      label: 'Pengiriman',
                      onTap: () {
                        if (loginname == "DRIVER") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ViewListRitase()),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ViewListDoOpr()),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiMiniCard(
                      icon: Icons.build_circle_outlined,
                      iconColor: const Color(0xFFD32F2F),
                      bgColor: const Color(0xFFFFEBEE),
                      value: storingValue,
                      unit: 'Kasus',
                      label: 'Storing / Mogok',
                      badge: countNotif,
                      onTap: () {
                        var isOK = globals.akses_pages == null
                            ? globals.akses_pages
                            : globals.akses_pages.where((x) => x == "OP");
                        final String uName =
                            (username ?? '').trim().toUpperCase();
                        final String lName =
                            (loginname ?? '').trim().toUpperCase();
                        final bool hasOp = isOK != null && isOK.isNotEmpty;
                        final bool isAllowed = uName == 'ADMIN' ||
                            lName == 'ADMIN' ||
                            uName == 'MECHANIC' ||
                            lName == 'MECHANIC' ||
                            uName == 'DRIVER' ||
                            lName == 'DRIVER' ||
                            hasOp;

                        if (isAllowed) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ViewListStoring()),
                          );
                        } else {
                          _navigateToListAbsensi('storing');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiMiniCard(
                      icon: Icons.how_to_reg_rounded,
                      iconColor: const Color(0xFF0288D1),
                      bgColor: const Color(0xFFE1F5FE),
                      value: hadirValue,
                      unit: 'Orang',
                      label: 'Staff Hadir',
                      onTap: () => _navigateToListAbsensi('hadir'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiMiniCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String value,
    required String unit,
    required String label,
    int badge = 0,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor.withOpacity(0.65),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bgColor, width: 1),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4.5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.grey.shade900,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        unit,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 10, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildBentoMenuGridCustom({required bool isDriver}) {
    final displayList = _mainMenuList;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.86),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withOpacity(0.9), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.grid_view_rounded,
                          color: Color(0xFFFF6600),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Modul Layanan',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  if (_anpServiceList.length > 1)
                    IconButton(
                      icon: const Icon(Icons.tune_rounded,
                          size: 18, color: Color(0xFFFF6600)),
                      onPressed: _showMenuCustomizer,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Atur Menu',
                    ),
                ],
              ),
              if (_isRunningInfoAllowedRole()) ...[
                const SizedBox(height: 12),
                _buildRunningInfoBanner(),
              ],
              const SizedBox(height: 14),
              if (displayList.isEmpty) _buildMenuLoadStatus(),
              if (displayList.isNotEmpty) GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.80,
                ),
                itemCount: displayList.length,
                itemBuilder: (context, index) {
                  final service = displayList[index];
                  final bool isMoreMenu = service.idKey == 999;
                  final bool hasNewBadge =
                      service.showNewBadge || service.badgeNewSince != null;
                  final bool hasAduanBadge = service.idKey == 35 &&
                      _aduanNotifCount > 0 &&
                      _isAduanHandlerForNotif();
                  final Color iconColor = isMoreMenu
                      ? primaryOrange
                      : (service.color ?? const Color(0xFFF05A22));

                  return GestureDetector(
                    onTap: () => _handleMenuTap(service),
                    child: Column(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: iconColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: iconColor
                                      .withOpacity(isMoreMenu ? 0.6 : 0.28),
                                  width: isMoreMenu ? 1.5 : 1,
                                ),
                              ),
                              child: Icon(
                                service.image,
                                color: iconColor,
                                size: 24,
                              ),
                            ),
                            if (hasNewBadge)
                              Positioned(
                                top: -3,
                                right: -3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF1744),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'NEW',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            if (isMoreMenu && _additionalMenuList.isNotEmpty)
                              Positioned(
                                top: -3,
                                right: -3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '+${_additionalMenuList.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            if (hasAduanBadge)
                              Positioned(
                                top: -3,
                                right: -3,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$_aduanNotifCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          service.title ?? '',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverDocumentHealthCustom() {
    var fromKir = '';
    var toKir = '';
    var fromSTNK = '';
    var toSTNK = '';
    var fromSIM = '';
    var toSIM = '';

    for (var i = 0; i < data.length; i++) {
      if (data[i]['name'] != null) {
        if (data[i]['name'] == 'sim') {
          fromSIM = data[i]['from']?.toString().toUpperCase() ?? '';
          toSIM = data[i]['to']?.toString().toUpperCase() ?? '';
        } else if (data[i]['name'] == 'stnk') {
          fromSTNK = data[i]['from']?.toString().toUpperCase() ?? '';
          toSTNK = data[i]['to']?.toString().toUpperCase() ?? '';
        } else if (data[i]['name'] == 'kir') {
          fromKir = data[i]['from']?.toString().toUpperCase() ?? '';
          toKir = data[i]['to']?.toString().toUpperCase() ?? '';
        }
      }
    }

    final simExpLabel = (fromSIM.isNotEmpty && toSIM.isNotEmpty)
        ? ' - '
        : (toSIM.isNotEmpty
            ? toSIM
            : (expireSIM.isNotEmpty ? expireSIM : 'Valid'));
    final stnkExpLabel = (fromSTNK.isNotEmpty && toSTNK.isNotEmpty)
        ? ' - '
        : (toSTNK.isNotEmpty ? toSTNK : 'Tersedia');
    final kirExpLabel = (fromKir.isNotEmpty && toKir.isNotEmpty)
        ? ' - '
        : (toKir.isNotEmpty ? toKir : 'Tersedia');

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.86),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withOpacity(0.9), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.verified_user_outlined,
                          size: 16, color: Color(0xFFFF6600)),
                      SizedBox(width: 6),
                      Text(
                        'Kelayakan Dokumen & Armada',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _showAllDriverDocumentsModal,
                    child: Row(
                      children: const [
                        Text(
                          'Semua',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6600),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            size: 14, color: Color(0xFFFF6600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // SIM Card: Tap opens SIM Photo
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _navigateToPhoto("SIM"),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3EB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFFFCC80), width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.badge_outlined,
                                color: Color(0xFFFF6600), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    simType.isNotEmpty ? simType : 'SIM Driver',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade900,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Exp: $simExpLabel',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // KIR Card: Tap opens KIR Photo
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _navigateToPhoto("KIR"),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFA5D6A7), width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.confirmation_number_outlined,
                                color: Color(0xFF2E7D32), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Uji KIR',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade900,
                                    ),
                                  ),
                                  Text(
                                    'Exp: $kirExpLabel',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  //
                  // STNK Card: Tap opens STNK Photo
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _navigateToPhoto("STNK"),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFFFE082), width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.assignment_outlined,
                                color: Color(0xFFF57F17), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'STNK',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade900,
                                    ),
                                  ),
                                  Text(
                                    'Exp: $stnkExpLabel',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Status Unit / ODO: Tap opens Unit Photo
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          _navigateToPhotoUnits("STATUS_UNIT", vhcid_units),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F5FE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFF81D4FA), width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.speed_rounded,
                                color: Color(0xFF0288D1), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vhcnopol.isNotEmpty
                                        ? (vhcnopol == null ||
                                                vhcnopol == 'null'
                                            ? '[Tidak Tersedia]'
                                            : vhcnopol)
                                        : 'Unit Truk',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade900,
                                    ),
                                    maxLines: 1, //
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    vhckm.isNotEmpty
                                        ? '${vhckm == null || vhckm == 'null' ? '0' : vhckm} KM'
                                        : 'Siap Jalan',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminAttendanceOverviewCustom() {
    String cleanSakit = sakit.replaceAll(RegExp(r'[^0-9]'), '').trim();
    if (cleanSakit.isEmpty) cleanSakit = '0';

    String cleanIzin = izin.replaceAll(RegExp(r'[^0-9]'), '').trim();
    if (cleanIzin.isEmpty) cleanIzin = '0';

    String cleanCuti = '0';
    String lastCuti = '0';
    String currentCuti = '0';

    if (cuti.isNotEmpty) {
      final matchCuti =
          RegExp(r'Cuti\s*:\s*(\d+)', caseSensitive: false).firstMatch(cuti);
      if (matchCuti != null) {
        cleanCuti = matchCuti.group(1) ?? '0';
      } else {
        final digits = cuti.replaceAll(RegExp(r'[^0-9]'), '').trim();
        if (digits.isNotEmpty) cleanCuti = digits;
      }

      final matchLast =
          RegExp(r'last\s*:?\s*(-?\d+)', caseSensitive: false).firstMatch(cuti);
      if (matchLast != null) {
        lastCuti = matchLast.group(1) ?? '0';
      }

      final matchCurrent =
          RegExp(r'current\s*:?\s*(-?\d+)', caseSensitive: false)
              .firstMatch(cuti);
      if (matchCurrent != null) {
        currentCuti = matchCurrent.group(1) ?? '0';
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.86),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withOpacity(0.9), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.pie_chart_outline_rounded,
                          size: 16, color: Color(0xFFFF6600)),
                      SizedBox(width: 6),
                      Text(
                        'Rekap Presensi Karyawan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.swipe_outlined,
                          size: 13, color: Colors.grey.shade400),
                      const SizedBox(width: 3),
                      Text(
                        'Geser',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildAttendancePill(
                      title: 'Sakit',
                      count: cleanSakit,
                      icon: Icons.sick_rounded,
                      color: const Color(0xFF0288D1),
                      bgColor: const Color(0xFFE1F5FE),
                      width: 96,
                      onTap: () => _navigateToListAbsensi('sakit'),
                    ),
                    const SizedBox(width: 8),
                    _buildAttendancePill(
                      title: 'Izin',
                      count: cleanIzin,
                      icon: Icons.event_busy_rounded,
                      color: const Color(0xFFF57C00),
                      bgColor: const Color(0xFFFFF3E0),
                      width: 96,
                      onTap: () => _navigateToListAbsensi('izin'),
                    ),
                    const SizedBox(width: 8),
                    _buildAttendancePill(
                      title: 'Cuti',
                      count: cleanCuti,
                      icon: Icons.beach_access_rounded,
                      color: const Color(0xFF7B1FA2),
                      bgColor: const Color(0xFFF3E5F5),
                      width: 96,
                      tooltip: 'Jumlah Cuti Diambil',
                      onTap: () => _navigateToListAbsensi('cuti'),
                    ),
                    const SizedBox(width: 8),
                    _buildAttendancePill(
                      title: 'Last',
                      count: lastCuti,
                      icon: Icons.history_rounded,
                      color: const Color(0xFF5E35B1),
                      bgColor: const Color(0xFFEDE7F6),
                      width: 96,
                      tooltip: 'Sisa Cuti Tahun Lalu (Last)',
                      onTap: () => _navigateToListAbsensi('cuti'),
                    ),
                    const SizedBox(width: 8),
                    _buildAttendancePill(
                      title: 'Current',
                      count: currentCuti,
                      icon: Icons.event_available_rounded,
                      color: const Color(0xFF00897B),
                      bgColor: const Color(0xFFE0F2F1),
                      width: 96,
                      tooltip: 'Sisa Cuti Tahun Ini (Current)',
                      onTap: () => _navigateToListAbsensi('cuti'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendancePill({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required Color bgColor,
    double? width,
    String? tooltip,
    VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip ?? title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: bgColor.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: bgColor, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 4),
                  Text(
                    count,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomBottomNavigationBar() {
    final bool isDriver = (loginname == 'DRIVER');

    if (isDriver) {
      return SafeArea(
        top: false,
        child: Container(
          height: 65,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Beranda',
                index: 0,
              ),
              // Floating Center QR Button: Triggers Driver Attendance or Attendance QR Sheet
              GestureDetector(
                onTap: () async {
                  if (_canManageAttendanceQr()) {
                    _showAttendanceQrSheet();
                  } else {
                    _handleMenuTap(const AnpService(
                      idKey: 15,
                      title: "Absensi",
                      image: Icons.qr_code,
                      color: primaryOrange,
                    ));
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6600), Color(0xFFE05500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6600).withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
              _buildBottomNavItem(
                icon: Icons.pin_drop_outlined,
                activeIcon: Icons.pin_drop_rounded,
                label: 'Maps',
                index: 1,
              ),
              _buildBottomNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profil',
                index: 2,
              ),
            ],
          ),
        ),
      );
    }

    // For Admin / Staff:
    return SafeArea(
      top: false,
      child: Container(
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Beranda',
              index: 0,
            ),
            if (_canManageAttendanceQr()) _buildAttendanceQrNavItem(),
            _buildBottomNavItem(
              icon: Icons.pin_drop_outlined,
              activeIcon: Icons.pin_drop_rounded,
              label: 'Maps',
              index: 1,
            ),
            _buildBottomNavItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profil',
              index: 2,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // MODAL DIALOGS & ACTION HANDLERS FOR REDESIGN DASHBOARD
  // =========================================================================

  void _showDriverRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 28),
            SizedBox(width: 8),
            Text('Rating Pengemudi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _driverAvgRate > 0 ? _driverAvgRate.toStringAsFixed(1) : '5.0',
              style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6600)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 1; i <= 5; i++)
                  Icon(
                    (_driverTotalRate > 0 && i <= _driverStarCount)
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: const Color(0xFFFFD700),
                    size: 24,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Total Ulasan: ${_driverTotalRate > 0 ? "$_driverTotalRate penilaian" : "Belum ada ulasan baru"}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'Pertahankan kinerja prima dan keselamatan berkendara untuk menjaga kepuasan pelanggan!',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _fetchDriverRating();
            },
            child: const Text('Refresh',
                style: TextStyle(
                    color: Color(0xFFFF6600), fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6600),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAllDriverDocumentsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.folder_shared_rounded,
                    color: Color(0xFFFF6600), size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Semua Dokumen & Verifikasi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.badge, color: Color(0xFFFF6600)),
              title: const Text('SIM Pengemudi'),
              subtitle: const Text('Lihat foto & masa berlaku SIM'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhoto("SIM");
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment, color: Color(0xFFF57F17)),
              title: const Text('STNK Kendaraan'),
              subtitle: const Text('Lihat foto & masa berlaku STNK'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhoto("STNK");
              },
            ),
            ListTile(
              leading: const Icon(Icons.confirmation_number,
                  color: Color(0xFF2E7D32)),
              title: const Text('Uji KIR'),
              subtitle: const Text('Lihat sertifikat laik jalan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhoto("KIR");
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.directions_car, color: Color(0xFF0288D1)),
              title: const Text('Status Unit / QR Pertamina'),
              subtitle: const Text('Cek kondisi fisik & nopol truk'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhotoUnits("STATUS_UNIT", vhcid_units);
              },
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.indigo),
              title: const Text('Dokumen Domisili'),
              subtitle: const Text('Surat keterangan tempat tinggal'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhoto("DOMISILI");
              },
            ),
            ListTile(
              leading: const Icon(Icons.family_restroom, color: Colors.purple),
              title: const Text('Foto Keluarga'),
              subtitle: const Text('Data verifikasi keluarga'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _navigateToPhoto("FAMILY");
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAllScheduledDoModal({required bool isMixer}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.list_alt_rounded,
                    color: Color(0xFFFF6600), size: 22),
                const SizedBox(width: 8),
                Text(
                  'Daftar Pengiriman DO (${data_list_do.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: data_list_do.length,
                itemBuilder: (context, index) {
                  final item = data_list_do[index];
                  return isMixer
                      ? _buildScheduleItemMixer(item)
                      : _buildScheduleItem(item);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickSearchModal() {
    String searchQuery = "";
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final query = searchQuery.trim().toLowerCase();

          // Search in DO
          final matchingDo = query.isEmpty
              ? <dynamic>[]
              : data_list_do.where((item) {
                  final num =
                      (item['do_number'] ?? '').toString().toLowerCase();
                  final dest =
                      (item['destination'] ?? '').toString().toLowerCase();
                  final orig = (item['origin'] ?? '').toString().toLowerCase();
                  final vhc =
                      (item['vehicle_id'] ?? '').toString().toLowerCase();
                  return num.contains(query) ||
                      dest.contains(query) ||
                      orig.contains(query) ||
                      vhc.contains(query);
                }).toList();

          // Search in Menus
          final matchingMenus = query.isEmpty
              ? _anpServiceList.take(6).toList()
              : _anpServiceList.where((svc) {
                  final title = (svc.title ?? '').toLowerCase();
                  return title.contains(query);
                }).toList();

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.search_rounded, color: Color(0xFFFF6600)),
                    const SizedBox(width: 8),
                    const Text(
                      'Pencarian Cepat',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Cari No DO, Nopol, atau Modul Menu...',
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFFF6600)),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) {
                    setModalState(() {
                      searchQuery = val;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: [
                      if (matchingDo.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'PENGIRIMAN / DO DITEMUKAN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6600),
                            ),
                          ),
                        ),
                        for (var item in matchingDo)
                          Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              leading: const Icon(Icons.assignment,
                                  color: Color(0xFFFF6600)),
                              title: Text(item['do_number']?.toString() ?? '-'),
                              subtitle: Text(
                                  '${item['origin'] ?? ''} → ${item['destination'] ?? ''}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pop(context);
                                if (login_type == 'MIXER') {
                                  _viewHistoryMixer(item);
                                } else {
                                  _viewHistory(item);
                                }
                              },
                            ),
                          ),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          query.isEmpty
                              ? 'MODUL LAYANAN POPULER'
                              : 'MODUL LAYANAN DITEMUKAN',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6600),
                          ),
                        ),
                      ),
                      for (var svc in matchingMenus)
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: (svc.color ?? const Color(0xFFFF6600))
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(svc.image,
                                color: svc.color ?? const Color(0xFFFF6600),
                                size: 20),
                          ),
                          title: Text(svc.title ?? ''),
                          trailing: const Icon(Icons.chevron_right, size: 18),
                          onTap: () {
                            Navigator.pop(context);
                            _handleMenuTap(svc);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
