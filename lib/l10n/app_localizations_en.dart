// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TireHub';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get cart => 'Cart';

  @override
  String get orders => 'Orders';

  @override
  String get profile => 'Profile';

  @override
  String get services => 'Services';

  @override
  String get promotions => 'Offers';

  @override
  String get login => 'Log in';

  @override
  String get logout => 'Log out';

  @override
  String get register => 'Create account';

  @override
  String get identifier => 'Mobile or email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get mobile => 'Mobile number';

  @override
  String get email => 'Email (optional)';

  @override
  String get individual => 'Individual';

  @override
  String get company => 'Company';

  @override
  String get companyName => 'Company name';

  @override
  String get commercialReg => 'Commercial registration no.';

  @override
  String get taxReg => 'Tax registration no. (optional)';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get otpTitle => 'Enter the code';

  @override
  String otpSent(String target) {
    return 'We sent a 6-digit code to $target';
  }

  @override
  String get verify => 'Verify';

  @override
  String get resend => 'Resend code';

  @override
  String get newPassword => 'New password';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get sendCode => 'Send code';

  @override
  String get welcome => 'Find the right tires, delivered and fitted.';

  @override
  String get featured => 'Featured tires';

  @override
  String get popularBrands => 'Popular brands';

  @override
  String get activeOffers => 'Active offers';

  @override
  String get serviceShortcuts => 'Services';

  @override
  String get installation => 'Installation';

  @override
  String get repair => 'Repair';

  @override
  String get replacement => 'Replacement';

  @override
  String get tireReturn => 'Return';

  @override
  String get width => 'Width';

  @override
  String get aspectRatio => 'Aspect ratio';

  @override
  String get rimDiameter => 'Rim';

  @override
  String get brand => 'Brand';

  @override
  String get season => 'Season';

  @override
  String get any => 'Any';

  @override
  String get minPrice => 'Min price';

  @override
  String get maxPrice => 'Max price';

  @override
  String get inStockOnly => 'In stock only';

  @override
  String get noResults => 'No tires match your search';

  @override
  String get addToCart => 'Add to cart';

  @override
  String get added => 'Added to cart';

  @override
  String get specifications => 'Specifications';

  @override
  String get loadIndex => 'Load index';

  @override
  String get speedRating => 'Speed rating';

  @override
  String get origin => 'Country of origin';

  @override
  String get warranty => 'Warranty';

  @override
  String warrantyMonths(int months) {
    return '$months months';
  }

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Out of stock';

  @override
  String deliveryEstimate(int days) {
    return 'Delivery in about $days days';
  }

  @override
  String get quantity => 'Quantity';

  @override
  String get emptyCart => 'Your cart is empty';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get deliveryCharge => 'Delivery';

  @override
  String get serviceCharge => 'Installation';

  @override
  String get discount => 'Discount';

  @override
  String get tax => 'Tax';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get coupon => 'Coupon code';

  @override
  String get apply => 'Apply';

  @override
  String get withInstallation => 'Add installation';

  @override
  String get deliveryMethod => 'Delivery method';

  @override
  String get delivery => 'Delivery';

  @override
  String get pickup => 'Pickup';

  @override
  String get address => 'Address';

  @override
  String get addAddress => 'Add address';

  @override
  String get selectAddress => 'Select an address';

  @override
  String get paymentMethod => 'Payment';

  @override
  String get cod => 'Cash on delivery';

  @override
  String get card => 'Debit / Credit card (Visa, Mastercard)';

  @override
  String get credit => 'Company credit';

  @override
  String get placeOrder => 'Place order';

  @override
  String get priceChanged => 'Prices changed. Please review the updated total.';

  @override
  String orderPlaced(String name) {
    return 'Order $name placed';
  }

  @override
  String get currentOrders => 'Current';

  @override
  String get previousOrders => 'Previous';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get orderDetails => 'Order details';

  @override
  String get trackDelivery => 'Track delivery';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelReason => 'Why are you cancelling?';

  @override
  String get invoice => 'Invoice';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get requestService => 'Request a service';

  @override
  String get serviceType => 'Service type';

  @override
  String get date => 'Date';

  @override
  String get timeSlot => 'Time slot';

  @override
  String get vehicle => 'Vehicle (make / model / plate)';

  @override
  String get notes => 'Notes';

  @override
  String get submit => 'Submit';

  @override
  String get requestReturn => 'Request a return';

  @override
  String get returnReason => 'Reason';

  @override
  String get myServices => 'My services';

  @override
  String get noServices => 'No service requests yet';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get addresses => 'Addresses';

  @override
  String get language => 'Language';

  @override
  String get companyInfo => 'Company';

  @override
  String get creditStatus => 'Credit status';

  @override
  String get requestCredit => 'Request credit terms';

  @override
  String get line1 => 'Street address';

  @override
  String get city => 'City';

  @override
  String get pinOnMap => 'Use my map location';

  @override
  String get driverOnTheWay => 'Your driver is on the way';

  @override
  String get trackingUnavailable =>
      'Live tracking is available while the driver is on the way.';

  @override
  String get genericError => 'Something went wrong';

  @override
  String get verifyMobileFirst =>
      'Please verify your mobile number to place orders.';

  @override
  String get support => 'Support';

  @override
  String get chat => 'Chat';

  @override
  String get chatWithDriver => 'Chat with driver';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String get chatClosed => 'This conversation is closed.';

  @override
  String get supportTeam => 'TireHub Support';

  @override
  String get newTicket => 'New ticket';

  @override
  String get subject => 'Subject';

  @override
  String get description => 'Description';

  @override
  String get callSupport => 'Call support';

  @override
  String get emailSupport => 'Email support';

  @override
  String get tickets => 'My tickets';

  @override
  String get noTickets => 'No tickets yet';

  @override
  String get maintenanceTitle => 'We\'ll be right back';

  @override
  String get helpWithOrder => 'Get help with this order';

  @override
  String get payNow => 'Pay now';

  @override
  String get awaitingPayment => 'Waiting for your card payment';

  @override
  String get paymentRefresh => 'I\'ve paid – refresh';

  @override
  String get instapay => 'InstaPay';

  @override
  String get instapayTitle => 'Pay with InstaPay';

  @override
  String get instapayAmount => 'Amount to transfer';

  @override
  String get instapayStep1 => 'Open your bank app or the InstaPay app.';

  @override
  String get instapayStep2 =>
      'Send exactly this amount to the address or number below.';

  @override
  String get instapayStep3 => 'Write the order number in the transfer note.';

  @override
  String get instapayStep4 =>
      'Enter the reference from your receipt here and tap Submit.';

  @override
  String get instapayAddress => 'InstaPay address';

  @override
  String get instapayMobile => 'Mobile number';

  @override
  String get instapayName => 'Account name';

  @override
  String get orderNumber => 'Order number';

  @override
  String get transferReference => 'Transfer reference (from your receipt)';

  @override
  String get transferNote => 'Note (optional)';

  @override
  String get addReceipt => 'Add receipt screenshot (optional)';

  @override
  String get receiptAdded => 'Receipt added';

  @override
  String get iHaveTransferred => 'I\'ve transferred – submit';

  @override
  String get awaitingConfirmation =>
      'We received your transfer details. We\'ll confirm your payment shortly.';

  @override
  String get completeInstapay => 'Complete InstaPay transfer';

  @override
  String get copied => 'Copied';

  @override
  String instapayDeadline(int hours) {
    return 'Please transfer within $hours hours or the order is cancelled.';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get required => 'Required';

  @override
  String get passwordHint => 'Use at least 8 characters';

  @override
  String get newHere => 'New to TireHub?';

  @override
  String get findYourSize => 'Find your tire size';

  @override
  String get sizeHint => 'Read it off the side of your tire';

  @override
  String get findTires => 'Find tires';

  @override
  String get searchTires => 'Brand, model or size';

  @override
  String get currentOrder => 'Your current order';

  @override
  String get seeAll => 'See all';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get showResults => 'Show tires';

  @override
  String tireCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tires',
      one: '1 tire',
    );
    return '$_temp0';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get perTire => 'per tire';

  @override
  String get viewCart => 'View cart';

  @override
  String get browseTires => 'Browse tires';

  @override
  String get removedFromCart => 'Removed from cart';

  @override
  String get undo => 'Undo';

  @override
  String get size => 'Size';

  @override
  String get productCode => 'Product code';

  @override
  String get stepPlaced => 'Placed';

  @override
  String get stepConfirmed => 'Confirmed';

  @override
  String get stepOnTheWay => 'On the way';

  @override
  String get stepDelivered => 'Delivered';

  @override
  String get stepPickedUp => 'Picked up';

  @override
  String get selectDate => 'Choose a date';

  @override
  String get yourVehicle => 'Your vehicle (optional)';

  @override
  String get vehicleMake => 'Make';

  @override
  String get vehicleModel => 'Model';

  @override
  String get plateNumber => 'Plate number';

  @override
  String get chooseTire => 'Choose a tire (optional)';

  @override
  String get cancelService => 'Cancel request';

  @override
  String get cancelServiceQuestion => 'Cancel this service request?';

  @override
  String get keepIt => 'Keep it';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAddressQuestion => 'Delete this address?';

  @override
  String get noAddresses => 'No saved addresses yet';

  @override
  String get noPromotions => 'No offers right now';

  @override
  String get returnHowMany => 'How many are you returning?';

  @override
  String get returnPickOne => 'Choose at least one tire to return';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get yourAccount => 'Your account';

  @override
  String get helpAndOffers => 'Help and offers';

  @override
  String get referenceTooShort => 'Enter the reference from your receipt';

  @override
  String get openInMaps => 'Open in Google Maps';

  @override
  String get serverAddress => 'Server address';

  @override
  String get serverHelp =>
      'Enter the address your TireHub administrator gave you.';

  @override
  String get serverConnect => 'Connect';

  @override
  String get serverInvalid =>
      'Enter a site address that starts with https, for example https://erp.example.com';

  @override
  String get serverNotFound =>
      'No TireHub site answered at this address. Check the spelling and your internet connection.';

  @override
  String get serverReset => 'Use the original address';
}
