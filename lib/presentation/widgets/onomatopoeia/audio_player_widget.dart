import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';

import 'package:onomatopoeia_app/l10n/app_localizations.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String soundPath;
  final Color? color;

  const AudioPlayerWidget({
    super.key,
    required this.soundPath,
    this.color,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      setState(() => _isPlaying = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      String assetPath = widget.soundPath;
      if (assetPath.startsWith('/')) {
        assetPath = assetPath.substring(1);
      }
      if (!assetPath.startsWith('assets/')) {
        assetPath = 'assets/$assetPath';
      }

      await _audioPlayer.play(AssetSource(assetPath));

      setState(() {
        _isPlaying = true;
        _isLoading = false;
      });

      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) {
          setState(() => _isPlaying = false);
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        _showAudioComingSoonDialog();
      }
    }
  }

  void _showAudioComingSoonDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.doraemonBlue),
            const SizedBox(width: 12),
            Text(l10n.comingSoon),
          ],
        ),
        content: Text(l10n.audioComingSoonDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: (widget.color ?? AppColors.doraemonBlue).withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: _playAudio,
        icon: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                _isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                color: widget.color ?? AppColors.doraemonBlue,
                size: 28,
              ),
        tooltip: _isPlaying ? l10n.stopAudio : l10n.listenPronunciation,
      ),
    );
  }
}
