import 'package:flutter/material.dart';
import '../sections/audience_section.dart';
import '../sections/evidence_section.dart';
import '../sections/features_section.dart';
import '../sections/final_cta_section.dart';
import '../sections/footer_section.dart';
import '../sections/hero_section.dart';
import '../sections/workflow_section.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _featuresKey = GlobalKey();
  final _howItWorksKey = GlobalKey();
  final _evidenceKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeroSection(
              onNavigateFeatures: () => _scrollTo(_featuresKey),
              onNavigateHowItWorks: () => _scrollTo(_howItWorksKey),
              onNavigateEvidence: () => _scrollTo(_evidenceKey),
            ),
            const AudienceSection(),
            KeyedSubtree(key: _featuresKey, child: const FeaturesSection()),
            KeyedSubtree(key: _howItWorksKey, child: const WorkflowSection()),
            KeyedSubtree(key: _evidenceKey, child: const EvidenceSection()),
            const FinalCtaSection(),
            const FooterSection(),
          ],
        ),
      ),
    );
  }
}
