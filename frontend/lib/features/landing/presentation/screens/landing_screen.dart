import 'package:flutter/material.dart';
import '../sections/audience_section.dart';
import '../sections/client_forms_section.dart';
import '../sections/faq_section.dart';
import '../sections/final_brief_section.dart';
import '../sections/final_cta_section.dart';
import '../sections/footer_section.dart';
import '../sections/hero_section.dart';
import '../sections/problem_section.dart';
import '../sections/product_preview_section.dart';
import '../sections/workflow_section.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _problemKey = GlobalKey();
  final _howItWorksKey = GlobalKey();
  final _formsKey = GlobalKey();
  final _faqKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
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
              onNavigateProblem: () => _scrollTo(_problemKey),
              onNavigateHowItWorks: () => _scrollTo(_howItWorksKey),
              onNavigateForms: () => _scrollTo(_formsKey),
              onNavigateFaq: () => _scrollTo(_faqKey),
            ),
            KeyedSubtree(
              key: _problemKey,
              child: ProblemSection(
                onHowItWorks: () => _scrollTo(_howItWorksKey),
              ),
            ),
            KeyedSubtree(
              key: _howItWorksKey,
              child: const WorkflowSection(),
            ),
            const ProductPreviewSection(),
            KeyedSubtree(
              key: _formsKey,
              child: const ClientFormsSection(),
            ),
            const FinalBriefSection(),
            const AudienceSection(),
            KeyedSubtree(
              key: _faqKey,
              child: const FaqSection(),
            ),
            const FinalCtaSection(),
            const FooterSection(),
          ],
        ),
      ),
    );
  }
}
