import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TireHub'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @promotions.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get promotions;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @identifier.
  ///
  /// In en, this message translates to:
  /// **'Mobile or email'**
  String get identifier;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobile;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get email;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get companyName;

  /// No description provided for @commercialReg.
  ///
  /// In en, this message translates to:
  /// **'Commercial registration no.'**
  String get commercialReg;

  /// No description provided for @taxReg.
  ///
  /// In en, this message translates to:
  /// **'Tax registration no. (optional)'**
  String get taxReg;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {target}'**
  String otpSent(String target);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resend;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Find the right tires, delivered and fitted.'**
  String get welcome;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured tires'**
  String get featured;

  /// No description provided for @popularBrands.
  ///
  /// In en, this message translates to:
  /// **'Popular brands'**
  String get popularBrands;

  /// No description provided for @activeOffers.
  ///
  /// In en, this message translates to:
  /// **'Active offers'**
  String get activeOffers;

  /// No description provided for @serviceShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get serviceShortcuts;

  /// No description provided for @installation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get installation;

  /// No description provided for @repair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get repair;

  /// No description provided for @replacement.
  ///
  /// In en, this message translates to:
  /// **'Replacement'**
  String get replacement;

  /// No description provided for @tireReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get tireReturn;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @aspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get aspectRatio;

  /// No description provided for @rimDiameter.
  ///
  /// In en, this message translates to:
  /// **'Rim'**
  String get rimDiameter;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Min price'**
  String get minPrice;

  /// No description provided for @maxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get maxPrice;

  /// No description provided for @inStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock only'**
  String get inStockOnly;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No tires match your search'**
  String get noResults;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @added.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get added;

  /// No description provided for @specifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specifications;

  /// No description provided for @loadIndex.
  ///
  /// In en, this message translates to:
  /// **'Load index'**
  String get loadIndex;

  /// No description provided for @speedRating.
  ///
  /// In en, this message translates to:
  /// **'Speed rating'**
  String get speedRating;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Country of origin'**
  String get origin;

  /// No description provided for @warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warranty;

  /// No description provided for @warrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String warrantyMonths(int months);

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get unavailable;

  /// No description provided for @deliveryEstimate.
  ///
  /// In en, this message translates to:
  /// **'Delivery in about {days} days'**
  String deliveryEstimate(int days);

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCart;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @deliveryCharge.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryCharge;

  /// No description provided for @serviceCharge.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get serviceCharge;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @coupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon code'**
  String get coupon;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @withInstallation.
  ///
  /// In en, this message translates to:
  /// **'Add installation'**
  String get withInstallation;

  /// No description provided for @deliveryMethod.
  ///
  /// In en, this message translates to:
  /// **'Delivery method'**
  String get deliveryMethod;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addAddress.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get addAddress;

  /// No description provided for @selectAddress.
  ///
  /// In en, this message translates to:
  /// **'Select an address'**
  String get selectAddress;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentMethod;

  /// No description provided for @cod.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cod;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Debit / Credit card (Visa, Mastercard)'**
  String get card;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Company credit'**
  String get credit;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get placeOrder;

  /// No description provided for @priceChanged.
  ///
  /// In en, this message translates to:
  /// **'Prices changed. Please review the updated total.'**
  String get priceChanged;

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order {name} placed'**
  String orderPlaced(String name);

  /// No description provided for @currentOrders.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentOrders;

  /// No description provided for @previousOrders.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousOrders;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetails;

  /// No description provided for @trackDelivery.
  ///
  /// In en, this message translates to:
  /// **'Track delivery'**
  String get trackDelivery;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelReason.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling?'**
  String get cancelReason;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @requestService.
  ///
  /// In en, this message translates to:
  /// **'Request a service'**
  String get requestService;

  /// No description provided for @serviceType.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get serviceType;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @timeSlot.
  ///
  /// In en, this message translates to:
  /// **'Time slot'**
  String get timeSlot;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle (make / model / plate)'**
  String get vehicle;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @requestReturn.
  ///
  /// In en, this message translates to:
  /// **'Request a return'**
  String get requestReturn;

  /// No description provided for @returnReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get returnReason;

  /// No description provided for @myServices.
  ///
  /// In en, this message translates to:
  /// **'My services'**
  String get myServices;

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No service requests yet'**
  String get noServices;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @companyInfo.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyInfo;

  /// No description provided for @creditStatus.
  ///
  /// In en, this message translates to:
  /// **'Credit status'**
  String get creditStatus;

  /// No description provided for @requestCredit.
  ///
  /// In en, this message translates to:
  /// **'Request credit terms'**
  String get requestCredit;

  /// No description provided for @line1.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get line1;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @pinOnMap.
  ///
  /// In en, this message translates to:
  /// **'Use my map location'**
  String get pinOnMap;

  /// No description provided for @driverOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Your driver is on the way'**
  String get driverOnTheWay;

  /// No description provided for @trackingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live tracking is available while the driver is on the way.'**
  String get trackingUnavailable;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericError;

  /// No description provided for @verifyMobileFirst.
  ///
  /// In en, this message translates to:
  /// **'Please verify your mobile number to place orders.'**
  String get verifyMobileFirst;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @chatWithDriver.
  ///
  /// In en, this message translates to:
  /// **'Chat with driver'**
  String get chatWithDriver;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get typeMessage;

  /// No description provided for @chatClosed.
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed.'**
  String get chatClosed;

  /// No description provided for @supportTeam.
  ///
  /// In en, this message translates to:
  /// **'TireHub Support'**
  String get supportTeam;

  /// No description provided for @newTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get newTicket;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @callSupport.
  ///
  /// In en, this message translates to:
  /// **'Call support'**
  String get callSupport;

  /// No description provided for @emailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get emailSupport;

  /// No description provided for @tickets.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get tickets;

  /// No description provided for @noTickets.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTickets;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be right back'**
  String get maintenanceTitle;

  /// No description provided for @helpWithOrder.
  ///
  /// In en, this message translates to:
  /// **'Get help with this order'**
  String get helpWithOrder;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @awaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your card payment'**
  String get awaitingPayment;

  /// No description provided for @paymentRefresh.
  ///
  /// In en, this message translates to:
  /// **'I\'ve paid – refresh'**
  String get paymentRefresh;

  /// No description provided for @instapay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay'**
  String get instapay;

  /// No description provided for @instapayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay with InstaPay'**
  String get instapayTitle;

  /// No description provided for @instapayAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to transfer'**
  String get instapayAmount;

  /// No description provided for @instapayStep1.
  ///
  /// In en, this message translates to:
  /// **'Open your bank app or the InstaPay app.'**
  String get instapayStep1;

  /// No description provided for @instapayStep2.
  ///
  /// In en, this message translates to:
  /// **'Send exactly this amount to the address or number below.'**
  String get instapayStep2;

  /// No description provided for @instapayStep3.
  ///
  /// In en, this message translates to:
  /// **'Write the order number in the transfer note.'**
  String get instapayStep3;

  /// No description provided for @instapayStep4.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference from your receipt here and tap Submit.'**
  String get instapayStep4;

  /// No description provided for @instapayAddress.
  ///
  /// In en, this message translates to:
  /// **'InstaPay address'**
  String get instapayAddress;

  /// No description provided for @instapayMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get instapayMobile;

  /// No description provided for @instapayName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get instapayName;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order number'**
  String get orderNumber;

  /// No description provided for @transferReference.
  ///
  /// In en, this message translates to:
  /// **'Transfer reference (from your receipt)'**
  String get transferReference;

  /// No description provided for @transferNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transferNote;

  /// No description provided for @addReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt screenshot (optional)'**
  String get addReceipt;

  /// No description provided for @receiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Receipt added'**
  String get receiptAdded;

  /// No description provided for @iHaveTransferred.
  ///
  /// In en, this message translates to:
  /// **'I\'ve transferred – submit'**
  String get iHaveTransferred;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'We received your transfer details. We\'ll confirm your payment shortly.'**
  String get awaitingConfirmation;

  /// No description provided for @completeInstapay.
  ///
  /// In en, this message translates to:
  /// **'Complete InstaPay transfer'**
  String get completeInstapay;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @instapayDeadline.
  ///
  /// In en, this message translates to:
  /// **'Please transfer within {hours} hours or the order is cancelled.'**
  String instapayDeadline(int hours);

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordHint;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New to TireHub?'**
  String get newHere;

  /// No description provided for @findYourSize.
  ///
  /// In en, this message translates to:
  /// **'Find your tire size'**
  String get findYourSize;

  /// No description provided for @sizeHint.
  ///
  /// In en, this message translates to:
  /// **'Read it off the side of your tire'**
  String get sizeHint;

  /// No description provided for @findTires.
  ///
  /// In en, this message translates to:
  /// **'Find tires'**
  String get findTires;

  /// No description provided for @searchTires.
  ///
  /// In en, this message translates to:
  /// **'Brand, model or size'**
  String get searchTires;

  /// No description provided for @currentOrder.
  ///
  /// In en, this message translates to:
  /// **'Your current order'**
  String get currentOrder;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show tires'**
  String get showResults;

  /// No description provided for @tireCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tire} other{{count} tires}}'**
  String tireCount(int count);

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @perTire.
  ///
  /// In en, this message translates to:
  /// **'per tire'**
  String get perTire;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @browseTires.
  ///
  /// In en, this message translates to:
  /// **'Browse tires'**
  String get browseTires;

  /// No description provided for @removedFromCart.
  ///
  /// In en, this message translates to:
  /// **'Removed from cart'**
  String get removedFromCart;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product code'**
  String get productCode;

  /// No description provided for @stepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get stepPlaced;

  /// No description provided for @stepConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stepConfirmed;

  /// No description provided for @stepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stepOnTheWay;

  /// No description provided for @stepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stepDelivered;

  /// No description provided for @stepPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get stepPickedUp;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get selectDate;

  /// No description provided for @yourVehicle.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle (optional)'**
  String get yourVehicle;

  /// No description provided for @vehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get vehicleMake;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleModel;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateNumber;

  /// No description provided for @chooseTire.
  ///
  /// In en, this message translates to:
  /// **'Choose a tire (optional)'**
  String get chooseTire;

  /// No description provided for @cancelService.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelService;

  /// No description provided for @cancelServiceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this service request?'**
  String get cancelServiceQuestion;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAddressQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this address?'**
  String get deleteAddressQuestion;

  /// No description provided for @noAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses yet'**
  String get noAddresses;

  /// No description provided for @noPromotions.
  ///
  /// In en, this message translates to:
  /// **'No offers right now'**
  String get noPromotions;

  /// No description provided for @returnHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many are you returning?'**
  String get returnHowMany;

  /// No description provided for @returnPickOne.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one tire to return'**
  String get returnPickOne;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @yourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get yourAccount;

  /// No description provided for @helpAndOffers.
  ///
  /// In en, this message translates to:
  /// **'Help and offers'**
  String get helpAndOffers;

  /// No description provided for @referenceTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference from your receipt'**
  String get referenceTooShort;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInMaps;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddress;

  /// No description provided for @serverHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the address your TireHub administrator gave you.'**
  String get serverHelp;

  /// No description provided for @serverConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serverConnect;

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a site address that starts with https, for example https://erp.example.com'**
  String get serverInvalid;

  /// No description provided for @serverNotFound.
  ///
  /// In en, this message translates to:
  /// **'No TireHub site answered at this address. Check the spelling and your internet connection.'**
  String get serverNotFound;

  /// No description provided for @serverReset.
  ///
  /// In en, this message translates to:
  /// **'Use the original address'**
  String get serverReset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
