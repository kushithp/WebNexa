import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient implements SupabaseClient {
  @override
  Future<int> from(String table) => throw UnimplementedError();

  @override
  StreamChannel<T> stream<T>(String table, {String? column}) =>
      throw UnimplementedError();

  @override
  Future signInAnonymously() => throw UnimplementedError();

  @override
  Future signInWithOAuth(OAuthProvider provider, {String? redirectTo}) =>
      throw UnimplementedError();

  @override
  Future signInWithPassword({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future signInWithOAuthCode(OAuthCodeConstants constants) =>
      throw UnimplementedError();

  @override
  Future signUp({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future signUpWithOAuth(OAuthProvider provider, {String? redirectTo}) =>
      throw UnimplementedError();

  @override
  Future signOut() => throw UnimplementedError();

  @override
  Future<int> delete(String table, {String? id}) => throw UnimplementedError();

  @override
  Future upsert(String table, Map<String, dynamic> data) => throw UnimplementedError();

  @override
  Future select(String table, {String? columns}) => throw UnimplementedError();

  @override
  Future upsertString(String table, String data) => throw UnimplementedError();

  @override
  Future runSQL(String sql) => throw UnimplementedError();

  @override
  Future<int> rpc(String functionName, {Map<String, dynamic}? parameters}) =>
      throw UnimplementedError();

  @override
  SupabaseConfig get config => throw UnimplementedError();

  @override
  int get maximumStreams => throw UnimplementedError();

  @override
  int get maxStreams => throw UnimplementedError();

  @override
  set maxStreams(int value) => throw UnimplementedError();

  @override
  T watch<T>(String table, {String? column, dynamic Function(T item)? filter}) =>
      throw UnimplementedError();

  @override
  T watch<T>(String table, String column, dynamic Function(T item)? filter) =>
      throw UnimplementedError();

  @override
  Future<int> update(String table, Map<String, dynamic> data,
      {String? id}) =>
      throw UnimplementedError();

  @override
  Future<int> upsertString(String table, String data) => throw UnimplementedError();

  @override
  Future<int> deleteString(String table, String id) => throw UnimplementedError();

  @override
  Future<int> increment(String table, String column, num amount) =>
      throw UnimplementedError();

  @override
  Future<int> upsertAll(String table, List<Map<String, dynamic>> rows) =>
      throw UnimplementedError();

  @override
  Future<int> deleteAll(String table) => throw UnimplementedError();

  @override
  Future<int> rpcString(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcBool(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcInt(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDouble(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcList(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcMap(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjects(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcObject(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> upsertMap(String table, Map<String, dynamic> data) =>
      throw UnimplementedError();

  @override
  Future<int> deleteMap(String table, String id) => throw UnimplementedError();

  @override
  Future<int> incrementMap(String table, String column, num amount) =>
      throw UnimplementedError();

  @override
  bool get isLoggedIn => throw UnimplementedError();

  @override
  Future<String> getProfileField(String field) => throw UnimplementedError();

  @override
  Future<String> getSession() => throw UnimplementedError();

  @override
  String? get accessToken => throw UnimplementedError();

  @override
  DateTime? get authUserCreatedAt => throw UnimplementedError();

  @override
  DateTime? get authUserUpdatedAt => throw UnimplementedError();

  @override
  String? get authUserEmail => throw UnimplementedError();

  @override
  String? get authUserId => throw UnimplementedError();

  @override
  String? get authUserAppMetadata => throw UnimplementedError();

  @override
  String? get authUserUserMetadata => throw UnimplementedError();

  @override
  String? get authUserPhone => throw UnimplementedError();

  @override
  String? get authUserIdToken => throw UnimplementedError();

  @override
  String? get authUserRefreshToken => throw UnimplementedError();

  @override
  DateTime? get authUserTokenExpiryTime => throw UnimplementedError();

  @override
  Future<int> refreshAuth() => throw UnimplementedError();

  @override
  Future<int> signInWithMagicLink(String email) => throw UnimplementedError();

  @override
  Future signInWith2FA(String otp) => throw UnimplementedError();

  @override
  Future<String> getJourneySessionId() => throw UnimplementedError();

  @override
  Future<String> getProvisioningToken() => throw UnimplementedError();

  @override
  Future setProfileField(String field, String value) => throw UnimplementedError();

  @override
  Future updateProfile(Map<String, dynamic> profile) => throw UnimplementedError();

  @override
  Future setSession(String session) => throw UnimplementedError();

  @override
  Future refreshSession() => throw UnimplementedError();

  @override
  Future signInWithEmailOTP(String email) => throw UnimplementedError();

  @override
  Future signUpWithEmailOTP(String email) => throw UnimplementedError();

  @override
  Future verifyOTP(String otp, OtpType type) => throw UnimplementedError();

  @override
  Future sendOTP(String email, OtpType type) => throw UnimplementedError();

  @override
  Future sendSignUpOTP(String email) => throw UnimplementedError();

  @override
  Future invite(String email, String? data) => throw UnimplementedError();

  @override
  Future signInWithGithub() => throw UnimplementedError();

  @override
  Future signInWithGoogle() => throw UnimplementedError();

  @override
  Future signInWithMicrosoft() => throw UnimplementedError();

  @override
  Future signInWithTwitter() => throw UnimplementedError();

  @override
  Future signInWithApple() => throw UnimplementedError();

  @override
  Future signInWithYahoo() => throw UnimplementedError();

  @override
  Future signInWithTwitch() => throw UnimplementedError();

  @override
  Future signInWithSpotify() => throw UnimplementedError();

  @override
  Future signInWithDiscord() => throw UnimplementedError();

  @override
  Future signInWithLine() => throw UnimplementedError();

  @override
  Future signInWithSlack() => throw UnimplementedError();

  @override
  Future signInWithEdmodo() => throw UnimplementedError();

  @override
  Future signInWithKeycloak() => throw UnimplementedError();

  @override
  Future signInWithAuth0() => throw UnimplementedError();

  @override
  Future signInWithAuth0Classic() => throw UnimplementedError();

  @override
  Future signInWithClerk() => throw UnimplementedError();

  @override
  Future signInWithSupabase() => throw UnimplementedError();

  @override
  Future signInWithKey({required String provider}) => throw UnimplementedError();

  @override
  Future signInWithSocial({required String provider}) => throw UnimplementedError();

  @override
  Future signInWithSocialProvider({
    required String provider,
    required String redirectTo,
  }) => throw UnimplementedError();

  @override
  Future signInWithIdToken({
    required String idToken,
    required String provider,
  }) => throw UnimplementedError();

  @override
  Future<String> getIdentityToken() => throw UnimplementedError();

  @override
  Future<String> getAccessToken() => throw UnimplementedError();

  @override
  Future<String> getRefreshToken() => throw UnimplementedError();

  @override
  Future<String> getAppToken() => throw UnimplementedError();

  @override
  Future<String> getClientToken() => throw UnimplementedError();

  @override
  Future<String> getServiceRoleToken() => throw UnimplementedError();

  @override
  bool get isServiceRole || true;

  @override
  Future setOptions(SetOptions options) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcStringFunc(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc2(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcStringFunc2(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc3(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcStringFunc3(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc4(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcStringFunc4(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc5(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc5(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc5(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc6(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcStringFunc6(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc7(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc7(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc7(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc8(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc8(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc8(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc8(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc8(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc8(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc8(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc8(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc9(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc9(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc9(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc10(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc10(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc10(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc11(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc11(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc11(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc12(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc12(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc12(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc13(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc13(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc13(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc14(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc14(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc14(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc15(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc15(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc15(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc16(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc16(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc16(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc17(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc17(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc17(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc17(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc17(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc17(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc17(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc17(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc18(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc18(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc18(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc19(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc19(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc19(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc20(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc20(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc20(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc21(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc21(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc21(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc22(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc22(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc22(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc22(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc22(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc22(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc22(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc22(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc23(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc23(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc23(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc24(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc24(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc24(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc24(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc24(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc24(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc24(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc24(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc25(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc25(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc25(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc26(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc26(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc26(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc26(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc26(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc26(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc26(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc26(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc27(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc27(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc27(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc28(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc28(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc28(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc28(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc28(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc28(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc28(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc28(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcListOfObjectsFunc29(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc29(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc29(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc30(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc30(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc30(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc31(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc31(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc31(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListOfObjectsFunc32(String functionName, String parameters) =>
      throw UnimplementedError();

  @override
  Future<int> rpcMapFunc32(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcListFunc32(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcObjectFunc32(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcDoubleFunc32(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcIntFunc32(String functionName, String parameters) => throw UnimplementedError();

  @override
  Future<int> rpcBoolFunc32(String functionName, String parameters) => throw UnimplementedError;

  @override
  Future<int> rpcStringFunc32(String functionName, String parameters) => throw UnimplementedError();
}