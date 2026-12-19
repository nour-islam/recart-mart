import 'auth_screens.dart';

export 'auth_screens.dart'
    show
        WelcomeChoiceScreen,
        CustomerLoginScreen,
        SellerLoginScreen,
        CustomerRegisterScreen,
        SellerRegisterScreen;

/// Backwards-compatible name: registration now has two different
/// pages, [CustomerRegisterScreen] and [SellerRegisterScreen]
/// (see auth_screens.dart). The plain name points at the customer one.
typedef RegisterScreen = CustomerRegisterScreen;
