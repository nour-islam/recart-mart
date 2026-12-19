import 'auth_screens.dart';

export 'auth_screens.dart'
    show
        WelcomeChoiceScreen,
        CustomerLoginScreen,
        SellerLoginScreen,
        CustomerRegisterScreen,
        SellerRegisterScreen;

/// Backwards-compatible name: the signed-out entry point is now the
/// "I'm a Customer / I'm a Seller" choice screen, which leads to two
/// different login pages (see auth_screens.dart).
typedef LoginScreen = WelcomeChoiceScreen;
