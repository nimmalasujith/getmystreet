class PaymentResult { final bool success; final String? errorMessage; final String? paymentId; PaymentResult(this.success, {this.errorMessage, this.paymentId}); }

abstract class PaymentService {
  /// A simple generic interface. Implement with the gateway of your choice.
  static Future<PaymentResult> processPayment({required double amount, required String currency}) async {
    // Example: integrate Razorpay / Stripe here.
    // For example using razorpay_flutter:
    //
    // final options = {
    //  'key': "<RAZORPAY_KEY>",
    //  'amount': (amount * 100).toInt(),
    //  'name': 'MyApp',
    //  'prefill': {'contact': userPhone, 'email': userEmail}
    // };
    // final razorpay = Razorpay();
    // final completer = Completer<PaymentResult>();
    // razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (p) => completer.complete(PaymentResult(true, paymentId: p.paymentId)));
    // razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (e) => completer.complete(PaymentResult(false, errorMessage: e.message)));
    // razorpay.open(options);
    //
    // return completer.future;

    // For now, simulate success for dev:
    await Future.delayed(Duration(milliseconds: 400));
    return PaymentResult(true, paymentId: "SIM_12345");
  }
}