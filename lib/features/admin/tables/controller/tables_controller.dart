import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:printing/printing.dart';
import 'package:vfoods/core/helpers/exports.dart';
import 'package:vfoods/core/models/request_model/table/create_table_request.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/services/local_db_service.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/core/services/web_share_service.dart';
import 'package:vfoods/features/admin/tables/widgets/add_table.dart';

class TablesController extends GetxController {
  final apiService = DioClient().apiService;
  final authController = Get.find<AuthController>();
  final GlobalKey qrKey = GlobalKey();
  RxList<TableModel> tableList = <TableModel>[].obs;
  RxList<TableModel> filteredTableList = <TableModel>[].obs;
  Rx<TableModel?> selectedTable = Rx<TableModel?>(null);
  RxList<PlatformFile> selectedFiles = <PlatformFile>[].obs;

  TextEditingController tableNameCtrl = TextEditingController();
  TextEditingController locationCtrl = TextEditingController();
  TextEditingController searchTableCtrl = TextEditingController();
  TextEditingController pricePerHourCtrl = TextEditingController();
  Rx<String?> selectedStatus = Rx<String?>(AppStrings.available);
  final RxBool isPrintingQr = false.obs;
  RxBool loading = true.obs;

  RxInt capacity = 1.obs;
  RxString tableNamePreview = ''.obs;
  RxList<String> selectedAmenities = <String>[].obs;
  RxList<String> availableAmenities = [
    'AC',
    'WiFi',
    'TV',
    'Window View',
    'Private',
    'Outdoor',
  ].obs;
  RxList<String> statusList = [
    AppStrings.available,
    AppStrings.occupied,
    AppStrings.reserved,
  ].obs;

  @override
  void onReady() {
    super.onReady();
    getTableList();
  }

  // Fetch tables
  void getTableList() async {
    final syncController = Get.find<SyncController>();
    try {
      loading.value = true;
      
      // Load from local database first
      final localData = await LocalDatabaseService.instance.getTables();
      if (localData != null) {
        final res = TableResponse.fromJson(localData);
        tableList.assignAll(res.tables ?? []);
        filteredTableList.assignAll(tableList);
        syncController.setStatus(SyncStatus.partiallySynced);
        // Hide main loading spinner immediately as we have data to show
        loading.value = false;
      }

      if (syncController.isOnline) {
        syncController.setStatus(SyncStatus.syncing);
        var res = await apiService.getTableList();
        tableList.assignAll(res.tables ?? []);
        
        await LocalDatabaseService.instance.saveTables(res.toJson());
        
        // Reset search and show all
        searchTableCtrl.clear();
        filteredTableList.assignAll(tableList);
        syncController.setStatus(SyncStatus.synced);
      }
    } catch (e, stackTrace) {
      if (tableList.isEmpty) {
        ErrorHandler.handleError(e, stackTrace: stackTrace);
      }
      syncController.setStatus(SyncStatus.offline);
    } finally {
      loading.value = false;
    }
  }

  // Filter tables by search query
  void onSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      filteredTableList.assignAll(tableList);
    } else {
      filteredTableList.assignAll(
        tableList.where((t) {
          final name = (t.tableNumber ?? '').toLowerCase();
          final location = (t.location ?? '').toLowerCase();
          return name.contains(q) || location.contains(q);
        }).toList(),
      );
    }
  }

  // Create new table
  void createTable() async {
    Helpers.hideKeyboard();
    try {
      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
        pricePerHour: pricePerHourCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(pricePerHourCtrl.text.trim()),
        amenities: selectedAmenities.isEmpty ? [] : selectedAmenities,
      );

      Helpers.showLoading();
      var res = await apiService.createTable(request);
      Get.back();
      Helpers.dismissLoadingWidget();

      if (res.table != null) {
        tableList.add(res.table!);
        resetController();
        Get.back();
        getTableList(); // Refresh and sync local store
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  // Delete table
  void deleteTable(TableModel table) async {
    try {
      Helpers.showLoading();
      await apiService.deleteTable(table.id!);
      Helpers.dismissLoadingWidget();
      tableList.removeWhere((t) => t.id == table.id);
      filteredTableList.removeWhere((t) => t.id == table.id);
      tableList.refresh();
      getTableList(); // Refresh and sync local store
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void onEditTableTap(TableModel table) {
    final latestTable =
        tableList.firstWhereOrNull((t) => t.id == table.id) ?? table;
    selectedTable.value = latestTable;

    tableNameCtrl.text = latestTable.tableNumber ?? '';
    locationCtrl.text = latestTable.location ?? '';
    selectedStatus.value =
        latestTable.status?.toLowerCase() ?? AppStrings.available;
    capacity.value = latestTable.capacity ?? 1;
    pricePerHourCtrl.text = latestTable.pricePerHour?.toString() ?? '';
    selectedAmenities.assignAll(latestTable.amenities ?? []);
    Get.to(() => const AddTableScreen());
  }

  void editTable({bool shouldNavigateBack = true}) async {
    if (selectedTable.value == null) return;
    try {
      Helpers.hideKeyboard();
      var request = CreateTableRequest(
        tableNumber: tableNameCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        status: selectedStatus.value ?? AppStrings.available,
        capacity: capacity.value,
        pricePerHour: pricePerHourCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(pricePerHourCtrl.text.trim()),
        amenities: selectedAmenities.isEmpty ? [] : selectedAmenities,
      );

      Helpers.showLoading();
      var res = await apiService.updateTable(selectedTable.value!.id!, request);
      Get.back();

      if (res.table != null) {
        int index =
            tableList.indexWhere((t) => t.id == selectedTable.value!.id);
        if (index != -1) tableList[index] = res.table!;
        tableList.refresh();
        resetController();
        getTableList(); // Refresh and sync local store
        if (shouldNavigateBack) {
          Get.back();
        }
      }
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  void createTableBulkUpload() async {
    Helpers.hideKeyboard();
    try {
      Helpers.showLoading();
      List<dio.MultipartFile> files = await Future.wait(
        selectedFiles.map((file) async {
          return await dio.MultipartFile.fromFile(
            file.path!,
            filename: file.name,
          );
        }),
      );
      var res = await apiService.createTableBulkUpload(files);
      Helpers.dismissLoadingWidget();
      Get.back();
      selectedFiles.clear();
      Helpers.showSnackBar(res.message ?? "");
      getTableList(); // refresh list after bulk upload
    } catch (e, stackTrace) {
      Helpers.dismissLoadingWidget();
      ErrorHandler.handleError(e, stackTrace: stackTrace);
    }
  }

  // Reset form
  void resetController() {
    tableNameCtrl.clear();
    locationCtrl.clear();
    pricePerHourCtrl.clear();
    selectedStatus.value = AppStrings.available;
    capacity.value = 1;
    selectedAmenities.clear();
    selectedTable.value = null;
    // Also refresh filtered list after any change
    filteredTableList.assignAll(tableList);
  }

  Future<void> captureAndSaveQr() async {
    try {
      isPrintingQr.value = true;

      await Future.delayed(const Duration(milliseconds: 200));
      Helpers.showLoading(text: "Capturing QR...");
      RenderRepaintBoundary boundary =
          qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      Helpers.dismissLoadingWidget();
      if (kIsWeb) {
        Helpers.showLoading(text: "Downloading QR...");
        await Future.delayed(const Duration(milliseconds: 300));
        WebShareService.downloadImage(
          bytes: pngBytes,
          filename: "QR_${DateTime.now().millisecondsSinceEpoch}.png",
        );
        Helpers.dismissLoadingWidget();
        Helpers.showSnackBar("QR downloaded!");
      } else if (!GetPlatform.isMobile) {
        await Printing.sharePdf(
          bytes: pngBytes,
          filename: "QR_${DateTime.now().millisecondsSinceEpoch}.png",
        );
        Helpers.showSnackBar("QR sent for download!");
      } else {
        final result = await SaverGallery.saveImage(
          pngBytes,
          quality: 100,
          name: "QR_${DateTime.now().millisecondsSinceEpoch}",
          androidRelativePath: "Pictures/JARRO",
          androidExistNotSave: false,
        );

        if (result.isSuccess) {
          Helpers.showSnackBar("QR saved to gallery!");
        } else {
          Helpers.showSnackBar("Failed to save QR");
        }
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar("Error saving QR");
    } finally {
      isPrintingQr.value = false;
    }
  }

  Future<void> captureAndShareQr() async {
    try {
      isPrintingQr.value = true;
      await Future.delayed(const Duration(milliseconds: 200));

      Helpers.showLoading(text: "Preparing QR...");

      RenderRepaintBoundary boundary =
          qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);

      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      Uint8List pngBytes = byteData!.buffer.asUint8List();

      Helpers.dismissLoadingWidget();

      if (kIsWeb) {
        // Web - Use WebShareService for sharing
        await WebShareService.shareImage(
          bytes: pngBytes,
          filename: "QR_${DateTime.now().millisecondsSinceEpoch}.png",
        );
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/qr_code.png').create();
        await file.writeAsBytes(pngBytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Scan this QR to order with JARRO',
        );
      }
    } catch (e) {
      Helpers.dismissLoadingWidget();
      Helpers.showSnackBar("Error sharing QR");
    } finally {
      isPrintingQr.value = false;
    }
  }
}
