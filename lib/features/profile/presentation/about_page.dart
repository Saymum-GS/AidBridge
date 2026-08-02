import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('About AidBridge'),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.appDescription,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoParagraph(
                  context,
                  'AidBridge is a Bangladesh-focused humanitarian coordination preview built to preserve the full workflow of reporting, routing, alerting, and responder assignment.',
                ),
                const Divider(height: 32),
                _buildInfoParagraph(
                  context,
                  'Project ownership and product direction are represented by Bornita Rahman where relevant across the workspace and preview data.',
                ),
                const Divider(height: 32),
                _buildInfoParagraph(
                  context,
                  'Bundled incidents, shelters, alerts, and contacts are fictional sample records created for demonstration and review. They should not be treated as official emergency instructions.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoParagraph(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
