import 'package:flutter/material.dart';

import '../../../../ble/lw003_device_session.dart';
import '../../../../ble/lw003_payload_content_config.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import 'payload_bitmask_page.dart';
import 'payload_other_content_page.dart';

class PayloadContentSelectionPage extends StatelessWidget {
  const PayloadContentSelectionPage({super.key, required this.session});

  final Lw003DeviceSession session;

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Payload Contents Selection',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                for (var i = 0; i < Lw003PayloadContentCatalog.all.length; i++) ...[
                  if (i > 0) const SettingsDivider(),
                  SettingsNavRow(
                    title: Lw003PayloadContentCatalog.all[i].title,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PayloadBitmaskPage(
                          session: session,
                          definition: Lw003PayloadContentCatalog.all[i],
                        ),
                      ),
                    ),
                  ),
                ],
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Unknown Content',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PayloadOtherContentPage(session: session),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
