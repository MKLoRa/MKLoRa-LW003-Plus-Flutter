import 'package:flutter/material.dart';

import '../../../ble/lw003.dart';
import '../../../viewmodels/ble_scan_view_model.dart';
import '../../widgets/ble_loading_overlay.dart';
import '../../widgets/common_confirm_dialog.dart';

Future<void> pushDetailPage(BuildContext context, Widget page) {
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

void showProtocolResultToast(BuildContext context, {required bool ok}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? 'Save Successfully！'
            : 'Opps！Save failed. Please check the input characters and try again.',
      ),
    ),
  );
}

void showProtocolTimeoutToast(BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text(Lw003ProtocolTimeoutException.userMessage)),
  );
}

Future<bool> saveWithToast(
  BuildContext context,
  Future<bool> Function() save,
) async {
  final ok = await save();
  if (!context.mounted) {
    return ok;
  }
  showProtocolResultToast(context, ok: ok);
  return ok;
}

/// Native reboot flow: show success dialog then return to the scan page.
Future<void> showRebootDisconnectDialogAndPopToScan(
  BuildContext context,
  Lw003DeviceSession session, {
  String? message,
}) async {
  forceHideBleLoading();
  await showCommonConfirmDialog(
    context: context,
    message: message ?? Lw003DisconnectEvent.reboot.message,
    confirmText: 'OK',
    actionColor: BleScanViewModel.titleBarColor,
    barrierDismissible: false,
    showCancel: false,
    useRootNavigator: true,
  );
  if (!context.mounted) {
    return;
  }
  await session.disconnect();
  if (!context.mounted) {
    return;
  }
  Navigator.of(context).popUntil((route) => route.isFirst);
}
