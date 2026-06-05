import 'lw003_param_key.dart';
import 'lw003_param_helpers.dart';
import 'lw003_protocol_api.dart';

/// Payload content flags for decoder export (native `PayloadFlag` / `SystemInfoActivity`).
class Lw003PayloadFlags {
  Lw003PayloadFlags({
    this.iBeacon = 0,
    this.eddystoneUid = 0,
    this.eddystoneUrl = 0,
    this.eddystoneTlm = 0,
    this.bxpIBeacon = 0,
    this.bxpDeviceInfo = 0,
    this.bxpAcc = 0,
    this.bxpTh = 0,
    this.bxpButton = 0,
    this.bxpTag = 0,
    this.bxpPir = 0,
    this.bxpTof = 0,
    this.otherType = 0,
  });

  int iBeacon;
  int eddystoneUid;
  int eddystoneUrl;
  int eddystoneTlm;
  int bxpIBeacon;
  int bxpDeviceInfo;
  int bxpAcc;
  int bxpTh;
  int bxpButton;
  int bxpTag;
  int bxpPir;
  int bxpTof;
  int otherType;

  static Future<Lw003PayloadFlags> load(Lw003ProtocolApi api) async {
    final results = await Future.wait([
      api.readParam(Lw003ParamKey.payloadIBeaconContent),
      api.readParam(Lw003ParamKey.payloadEddystoneUidContent),
      api.readParam(Lw003ParamKey.payloadEddystoneUrlContent),
      api.readParam(Lw003ParamKey.payloadEddystoneTlmContent),
      api.readParam(Lw003ParamKey.payloadBxpIBeaconContent),
      api.readParam(Lw003ParamKey.payloadBxpDeviceInfoContent),
      api.readParam(Lw003ParamKey.payloadBxpAccContent),
      api.readParam(Lw003ParamKey.payloadBxpThContent),
      api.readParam(Lw003ParamKey.payloadBxpButtonContent),
      api.readParam(Lw003ParamKey.payloadBxpTagContent),
      api.readParam(Lw003ParamKey.payloadBxpPirContent),
      api.readParam(Lw003ParamKey.payloadBxpTofContent),
      api.readParam(Lw003ParamKey.payloadOtherContent),
    ]);
    int flag(List<int> data) => Lw003ParamHelpers.bytesToInt(data);
    return Lw003PayloadFlags(
      iBeacon: flag(results[0].data),
      eddystoneUid: flag(results[1].data),
      eddystoneUrl: flag(results[2].data),
      eddystoneTlm: flag(results[3].data),
      bxpIBeacon: flag(results[4].data),
      bxpDeviceInfo: flag(results[5].data),
      bxpAcc: flag(results[6].data),
      bxpTh: flag(results[7].data),
      bxpButton: flag(results[8].data),
      bxpTag: flag(results[9].data),
      bxpPir: flag(results[10].data),
      bxpTof: flag(results[11].data),
      otherType: flag(results[12].data),
    );
  }

  Map<String, int> toJson() => {
        'iBeacon': iBeacon,
        'EddystoneUID': eddystoneUid,
        'EddystoneURL': eddystoneUrl,
        'EddystoneTLM': eddystoneTlm,
        'BXPiBeacon': bxpIBeacon,
        'BXPDeviceInfo': bxpDeviceInfo,
        'BXPACC': bxpAcc,
        'BXPTH': bxpTh,
        'BXPButton': bxpButton,
        'BXPTag': bxpTag,
        'BXPPIR': bxpPir,
        'BXPTOF': bxpTof,
        'OtherType': otherType,
      };
}
