import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: CanaryDeploymentExample()));

// Use the same stable ID for every evaluation. For ERP, pass companyId.
int rolloutBucket(String stableId, String rolloutKey) {
  final bytes = sha256.convert(utf8.encode(jsonEncode([rolloutKey, stableId]))).bytes;
  final number = bytes[0] * 16777216 +
      bytes[1] * 65536 + bytes[2] * 256 + bytes[3];
  return number % 100;
}

bool isFeatureEnabled({
  required String stableId,
  required String rolloutKey,
  required int percentage,
  required bool killSwitch,
}) {
  if (killSwitch || stableId.isEmpty || percentage < 0 || percentage > 100) {
    return false;
  }
  return rolloutBucket(stableId, rolloutKey) < percentage;
}

class CanaryDeploymentExample extends StatefulWidget {
  const CanaryDeploymentExample({super.key});

  @override
  State<CanaryDeploymentExample> createState() =>
      _CanaryDeploymentExampleState();
}

class _CanaryDeploymentExampleState
    extends State<CanaryDeploymentExample> {
  int percentage = 5;
  bool killSwitch = false;
  final companyId = TextEditingController(text: 'company-42');
  static const rolloutKey = 'dashboard-v2';

  @override
  void dispose() {
    companyId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = isFeatureEnabled(
      stableId: companyId.text,
      rolloutKey: rolloutKey,
      percentage: percentage,
      killSwitch: killSwitch,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Canary Deployment')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Feature rollout simulation (not binary deployment)'),
          const SizedBox(height: 16),
          TextField(
            controller: companyId,
            decoration: const InputDecoration(labelText: 'Company ID'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text('Rollout: $percentage%'),
          Slider(
            value: percentage.toDouble(),
            max: 100,
            divisions: 100,
            label: '$percentage%',
            onChanged: (value) => setState(() => percentage = value.round()),
          ),
          SwitchListTile(
            title: const Text('Emergency kill switch'),
            value: killSwitch,
            onChanged: (value) => setState(() => killSwitch = value),
          ),
          Text('Company bucket: ${rolloutBucket(companyId.text, rolloutKey)}'),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(enabled ? 'New Dashboard (V2)' : 'Stable Dashboard (V1)'),
            ),
          ),
        ],
      ),
    );
  }
}
