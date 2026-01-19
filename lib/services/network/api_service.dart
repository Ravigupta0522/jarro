import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:vfoods/core/models/common_response.dart';
import 'package:vfoods/core/models/request_model/auth/send_otp_request.dart';
import 'package:vfoods/core/models/request_model/auth/verify_otp_requset.dart';
import 'package:vfoods/core/models/request_model/invoice/create_invoice_req.dart';
import 'package:vfoods/core/models/request_model/manual_billing/manual_billing_req.dart';
import 'package:vfoods/core/models/request_model/notifications/save_token_request.dart';
import 'package:vfoods/core/models/request_model/user_feedback/user_feedback_req.dart';
import 'package:vfoods/core/models/request_model/users/user_menu_request.dart';
import 'package:vfoods/core/models/request_model/users/place_order_request.dart';
import 'package:vfoods/core/models/response_model/admin_order/admin_order_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/create_invoice_response.dart';
import 'package:vfoods/core/models/response_model/admin_order/get_invoice_res.dart';
import 'package:vfoods/core/models/response_model/admin_order/order_count_response.dart';
import 'package:vfoods/core/models/response_model/manual_billing/manual_billing_res.dart';
import 'package:vfoods/core/models/response_model/auth/send_otp_response.dart';
import 'package:vfoods/core/models/response_model/auth/forget_pass_response.dart';
import 'package:vfoods/core/models/response_model/auth/verify_otp_response.dart';
import 'package:vfoods/core/models/response_model/auth/login_response.dart';
import 'package:vfoods/core/models/response_model/category/category_response.dart';
import 'package:vfoods/core/models/bulk_upload_response.dart';
import 'package:vfoods/core/models/response_model/category/create_category_response.dart';
import 'package:vfoods/core/models/response_model/category/update_category_response.dart';
import 'package:vfoods/core/models/response_model/inventory/inventory_response.dart';
import 'package:vfoods/core/models/response_model/invoice/user_invoice_details_response.dart';
import 'package:vfoods/core/models/response_model/menu/common_menu_res.dart';
import 'package:vfoods/core/models/response_model/menu/menu_response.dart';
import 'package:vfoods/core/models/response_model/notifications/count_notification.dart';
import 'package:vfoods/core/models/response_model/notifications/notification_history.dart';
import 'package:vfoods/core/models/response_model/notifications/save_token_response.dart';
import 'package:vfoods/core/models/response_model/payments/get_payment_res.dart';
import 'package:vfoods/core/models/response_model/payments/payment_approval_response.dart';
import 'package:vfoods/core/models/response_model/payments/submit_payment_response.dart';
import 'package:vfoods/core/models/response_model/settings/payment_gst_response.dart';
import 'package:vfoods/core/models/response_model/subscription/get_subscription_response.dart';
import 'package:vfoods/core/models/response_model/table/create_table_response.dart';
import 'package:vfoods/core/models/response_model/table/table_response.dart';
import 'package:vfoods/core/models/response_model/table/update_table_response.dart';
import 'package:vfoods/core/models/response_model/user_feedback/user_feedback_response.dart';
import 'package:vfoods/core/models/response_model/user_order/order_history_response.dart';
import 'package:vfoods/core/models/response_model/user_order/user_menu_response.dart';
import 'package:vfoods/core/models/response_model/user_order/place_order_response.dart';
import 'package:vfoods/core/models/response_model/user_order/qr_info_response.dart';
import '../../core/models/request_model/auth/forget_pass_request.dart';
import '../../core/models/request_model/auth/login_request.dart';
import '../../core/models/request_model/table/create_table_request.dart';
import '../../core/models/response_model/auth/auth_banner_response.dart';
import '../../core/models/response_model/invoice/user_invoices_response.dart';
import '../../core/models/response_model/restaurant/restaurant_settings_response.dart';
import '../../core/models/response_model/analytics/analytics_dashboard_res.dart';
import '../../core/models/response_model/analytics/menu_analysis.dart';
import '../../core/models/response_model/analytics/revenue_analytics.dart';
import '../../core/models/response_model/analytics/order_analytics.dart';
import '../../core/models/response_model/analytics/payment_stats.dart';
import '../../core/models/response_model/analytics/hourly_trends.dart';
import 'package:vfoods/core/models/response_model/whatsapp/whatsapp_invoice_response.dart';
import 'package:vfoods/core/models/response_model/user_order/full_menu_response.dart';

part 'api_service.g.dart';
//  USe this command to generate code    flutter pub run build_runner build --delete-conflicting-outputs

@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @POST("/api/auth/login")
  Future<LoginResponse> login(@Body() LoginRequest requestModel);

  @GET("/api/category")
  Future<CategoriesResponse> getCategoryList({
    @Query("query") String? query,
    @Query("limit") int? limit,
    @Query("page") int? page,
  });

  @POST("/api/category/create")
  @MultiPart()
  Future<CreateCategoryResponse> createCategory(
    @Part(name: "name") String name,
    @Part(name: "image") List<MultipartFile> image,
  );

  @POST("/api/category/bulk-upload")
  @MultiPart()
  Future<BulkUploadResponse> createCategoryBulkUpload(
    @Part(name: "file") List<MultipartFile> file,
  );

  @PUT("/api/category/{id}")
  @MultiPart()
  Future<UpdateCategoryResponse> updateCategory(
    @Path("id") String categoryId,
    @Part(name: "name") String name,
    @Part(name: "image") List<MultipartFile> image,
  );

  @DELETE("/api/category/{id}")
  Future<CommonResponse> deleteCategory(
    @Path("id") String categoryId,
  );

  @GET("/api/table/")
  Future<TableResponse> getTableList({
    @Query("limit") int? limit,
    @Query("page") int? page,
  });

  @POST("/api/table/create")
  Future<CreateTableResponse> createTable(@Body() CreateTableRequest request);

  @POST("/api/table/bulk-upload")
  @MultiPart()
  Future<BulkUploadResponse> createTableBulkUpload(
    @Part(name: "file") List<MultipartFile> file,
  );

  @PUT("/api/table/{id}")
  Future<UpdateTableResponse> updateTable(
    @Path("id") String tableId,
    @Body() CreateTableRequest request,
  );
  @DELETE("/api/table/{id}")
  Future<CommonResponse> deleteTable(
    @Path("id") String tableId,
  );

  @GET("/api/menu/")
  Future<MenuResponse> getMenuList({
    @Query("limit") int? limit,
    @Query("page") int? page,
    @Query("categoryId") String? categoryId,
    @Query("isAvailable") bool? isAvailable,
    @Query("query") String? query,
  });

  @POST("/api/menu/create")
  @MultiPart()
  Future<CreateMenuResponse> createMenu(
    @Part(name: "name") String name,
    @Part(name: "categoryId") String categoryId,
    @Part(name: "preparationTime") int preparationTime,
    @Part(name: "description") String description,
    @Part(name: "variants") String variantsJson,
    @Part(name: "images") List<MultipartFile> files,
    @Part(name: "isAvailable") bool isAvailable,
  );

  @PUT("/api/menu/{id}")
  @MultiPart()
  Future<CreateMenuResponse> updateMenu(
    @Path("id") String menuId,
    @Part(name: "name") String name,
    @Part(name: "categoryId") String categoryId,
    @Part(name: "preparationTime") int preparationTime,
    @Part(name: "description") String description,
    @Part(name: "variants") String variantsJson,
    @Part(name: "images") List<MultipartFile> files,
    @Part(name: "isAvailable") bool isAvailable,
  );

  @POST("/api/menu/bulk-upload")
  @MultiPart()
  Future<BulkUploadResponse> createMenuBulkUpload(
    @Part(name: "file") List<MultipartFile> file,
  );

  @DELETE("/api/menu/{id}")
  Future<CommonResponse> deleteMenu(
    @Path("id") String menuId,
  );
  @POST("/api/auth/send-otp")
  Future<SendOtpResponse> createSendOtp(@Body() SendeOtpRequest request);

  @POST("/api/auth/verify-otp")
  Future<CreateVerifyOtpResponse> createVerifyOtp(
      @Body() CreateVerifyOtpRequest request);

  @POST("/api/auth/forgot-password")
  Future<ForgetPasswordResponse> forgotPassword(
      @Body() ForgetPasswordRequest request);

  @GET("/api/auth/banners")
  Future<AuthBanerResponse> getBanners();

  @GET("/api/restaurant/inventory/")
  Future<GetInventoryResponse> getInventory();

  @GET("/api/user/qr-info/{id}")
  Future<QrInfoResponse> getTableInfo(
    @Path("id") String id,
  );

  @POST("/api/user/get-menu")
  Future<UserMenuResponse> userGetMenu(@Body() UserMenuRequest request);

  @GET("/api/user/get-menu-details/{id}")
  Future<MenuItem> getMenuDetails(
    @Path("id") String id,
  );

  @POST("/api/user/place-order")
  Future<PlaceOrderResponse> placeOrder(@Body() PlaceOrderRequest request);

  @GET("/api/user/orders")
  Future<OrderHistoryResponse> getUserOrders({
    @Query("userId") String? userId,
    @Query("status") String? status,
    @Query("mobile") String? mobile,
    @Query("restaurantId") String? restaurantId,
  });

  @GET("/api/orders")
  Future<AdminOrderResponse> getAdminOrders({
    @Query("restaurantId") String? restaurantId,
    @Query("status") String? status,
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("search") String? search,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("parentOrderId") String? parentOrderId,
  });

  @PUT("/api/orders/status/{orderId}")
  Future<CommonResponse> updateOrderStatus(
    @Path("orderId") String orderId,
    @Body() Map<String, dynamic> body,
  );

  @GET("/api/orders/count")
  Future<OrderCountResponse> getOrdersCount();

  @GET("/api/orders/{orderId}")
  Future<SingleOrderResponse> getOrderById(
    @Path("orderId") String orderId,
  );

  @GET("/api/subscriptions/plan")
  Future<GetSubscriptionResponse> getSubscriptionPlans();

  @GET("/api/invoices")
  Future<GetInvoicesResponce> getInvoices({
    @Query("userName") String? userName,
    @Query("userMobile") String? userMobile,
    @Query("page") int? page,
    @Query("limit") int? limit,
  });

  @POST("/api/invoices/create")
  Future<CreateInvoicesResponse> createInvoice(
    @Body() CreateInvoicesRequest request,
  );

  @GET("/api/user/invoices")
  Future<UserInvoicesResponse> getUserInvoices({
    @Query("mobile") required String mobile,
    @Query("page") int? page,
    @Query("limit") int? limit,
  });

  @GET("/api/user/invoice/{invoiceId}")
  Future<UserInvoiceDetailsResponse> getUserInvoicesDetails(
    @Path("invoiceId") String invoiceId,
  );

  @POST("/api/fcm/save-token")
  Future<SaveTokenResponse> saveFmcToken(
    @Body() SaveTokenRequest request,
  );

  @PATCH("/api/menu/{menuId}/availability")
  Future<CommonResponse> updateMenuAvailability(
    @Path("menuId") String menuId,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/auth/settings/payment")
  @MultiPart()
  Future<PaymentGstResponse> paymentGST(
    @Part(name: "upiId") String? upiId,
    @Part(name: "gstNumber") String? gstNumber,
    @Part(name: "charges") String? charges,
    @Part(name: "qrCode") List<MultipartFile>? qrCode,
  );

  @GET("/api/auth/settings/payment")
  Future<PaymentGstResponse> getPaymentGST();

  @POST("/api/auth/settings/logo")
  @MultiPart()
  Future<LoginResponse> uplodeLogo(
    @Part(name: "logo") List<MultipartFile> logo,
  );
  @PUT("/api/restaurant/")
  Future<RestaurantSettingsResponse> updateRestaurantWorkingHours(
    @Body() Map<String, dynamic> body,
  );

  @PUT("/api/restaurant/profile")
  Future<LoginResponse> updateRestaurantProfile(
    @Body() Map<String, dynamic> body,
  );

  @GET("/api/analytics/dashboard")
  Future<AnalyticsDashboardResponse> getAnalyticsDashboard({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });

  @GET("/api/analytics/menu-performance")
  Future<MenuAnalysis> getMenuPerformance({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("limit") int? limit,
  });

  @GET("/api/analytics/revenue")
  Future<RevenueAnalytics> getRevenueAnalytics({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("groupBy") String? groupBy,
  });

  @GET("/api/analytics/orders")
  Future<OrderAnalytics> getOrderAnalytics({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("groupBy") String? groupBy,
  });

  @GET("/api/analytics/payment-stats")
  Future<PaymentStats> getPaymentStats({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });

  @GET("/api/analytics/hourly-trends")
  Future<HourlyTrends> getHourlyTrends({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });
  @POST("/api/invoices/manual-order")
  Future<ManualBillingResponce> createManualBilling(
    @Body() ManualBillingRequest request,
  );

  @POST("/api/user/feedback/submit")
  Future<UserFeedbackResponse> submitUserFeedback(
    @Body() UserFeedbackRequest request,
  );

  @GET("/api/user/feedback/restaurant")
  Future<UserFeedbackResponse> getUserFeedback({
    @Query("page") int? page,
    @Query("limit") int? limit,
  });

  @GET("/api/payment/pending")
  Future<GetPaymentResponse> getPaymentSubmissions({
    @Query("page") int? page,
    @Query("limit") int? limit,
    @Query("status") String? status,
  });

  @POST("/api/payment/{id}/approve")
  Future<PaymentApprovalResponce> approvePayment(
    @Path("id") String id,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/payment/{id}/reject")
  Future<PaymentApprovalResponce> rejectPayment(
    @Path("id") String id,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/user/payment/submit")
  @MultiPart()
  Future<SubmitPaymentResponse> submitPayment(
    @Part(name: "username") String userName,
    @Part(name: "mobile") String userMobile,
    @Part(name: "restaurantId") String restaurantId,
    @Part(name: "tableId") String tableId,
    @Part(name: "amount") String amount,
    @Part(name: "screenshot") List<MultipartFile> screenshot,
    @Part(name: "comments") String? comments,
  );

  @GET("/api/public/notifications/unread-count")
  Future<CountNotificationResponce> getUnreadNotificationCount({
    @Query("mobileNumber") required String mobileNumber,
  });

  @GET("/api/public/notifications/history")
  Future<NotificationHistoryResponce> getNotificationHistory({
    @Query("mobileNumber") required String mobileNumber,
    @Query("page") int? page,
    @Query("limit") int? limit,
  });

  @DELETE("/api/public/notifications/{id}")
  Future<CommonResponse> deleteNotification(
    @Path("id") String notificationId,
    @Query("mobileNumber") String mobileNumber,
  );

  @PATCH("/api/public/notifications/{id}/read")
  Future<CommonResponse> markNotificationAsRead(
    @Path("id") String notificationId,
    @Body() Map<String, dynamic> body,
  );

  @POST("/api/whatsapp/send-invoice")
  @MultiPart()
  Future<WhatsappInvoiceResponse> sendInvoiceOnWhatsapp(
    @Part(name: "customerMobile") String customerMobile,
    @Part(name: "customerName") String customerName,
    @Part(name: "orderNumber") String orderNumber,
    @Part(name: "totalAmount") String totalAmount,
    @Part(name: "invoiceImage") List<MultipartFile> invoiceImage,
  );

  @GET("/api/user/full-menu")
  Future<GetFullMenuResponse> getFullMenu({
    @Query("restaurantId") required String restaurantId,
    @Query("limit") int? limit,
  });
}
