import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:onomatopoeia_app/core/themes/app_text_styles.dart';
import 'package:onomatopoeia_app/core/themes/app_colors.dart';
import 'package:onomatopoeia_app/data/models/onomatopoeia_model.dart';
import 'package:onomatopoeia_app/data/providers/onomatopoeia_provider.dart';

class OnomatopoeiaDetailsPage extends StatefulWidget {
  final Onomatopoeia onomatopoeia;

  const OnomatopoeiaDetailsPage({super.key, required this.onomatopoeia});

  @override
  State<OnomatopoeiaDetailsPage> createState() =>
      _OnomatopoeiaDetailsPageState();
}

class _OnomatopoeiaDetailsPageState extends State<OnomatopoeiaDetailsPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoadingSound = false;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.onomatopoeia.isFavorite;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<OnomatopoeiaProvider>(context, listen: false)
            .incrementViewCount(widget.onomatopoeia.id);
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    // For this version, if we know audio is missing or it fails
    // we show a proper message to the user.
    if (_isPlaying) {
      await _audioPlayer.stop();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }

    setState(() => _isLoadingSound = true);

    try {
      // In a real-world app, you might check if the file exists first.
      // For now, we try to play and catch the error to show a friendly message.
      await _audioPlayer.play(AssetSource(widget.onomatopoeia.soundPath));

      setState(() {
        _isPlaying = true;
        _isLoadingSound = false;
      });

      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) setState(() => _isPlaying = false);
      });
    } catch (e) {
      setState(() => _isLoadingSound = false);
      
      if (mounted) {
        _showAudioMissingDialog();
      }
    }
  }

  void _showAudioMissingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.doraemonBlue),
            SizedBox(width: 10),
            Text('Audio Coming Soon'),
          ],
        ),
        content: const Text(
          'We are currently recording high-quality audio for this word. It will be available in the next app update!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _toggleFavorite() {
    final provider = Provider.of<OnomatopoeiaProvider>(context, listen: false);
    provider.toggleFavorite(widget.onomatopoeia.id);
    setState(() {
      _isFavorite = !_isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _shareOnomatopoeia() async {
    final onomatopoeia = widget.onomatopoeia;
    final String shareText = '''
📚 Learn Japanese Onomatopoeia! 🇯🇵

🔊 Word: ${onomatopoeia.japanese} (${onomatopoeia.romaji})
📖 Meaning: ${onomatopoeia.meaning}
📂 Category: ${onomatopoeia.category}

📝 Example: ${onomatopoeia.exampleSentence}
━━━━━━━━━━━━━━━━━━━━━
Download Japanese Onomatopoeia App to learn more!
    ''';

    await Share.share(shareText, subject: 'Learn ${onomatopoeia.japanese}');
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Animal': return AppColors.animalColor;
      case 'Nature': return AppColors.natureColor;
      case 'Weather': return AppColors.weatherColor;
      case 'Human': return AppColors.humanColor;
      case 'Emotions': return AppColors.emotionColor;
      case 'Object': return AppColors.objectColor;
      case 'Food': return AppColors.foodColor;
      case 'Vehicle': return AppColors.vehicleColor;
      case 'Music': return AppColors.musicColor;
      case 'Technology': return AppColors.technologyColor;
      case 'Sports': return AppColors.sportsColor;
      case 'Work': return AppColors.workColor;
      case 'Magic': return AppColors.magicColor;
      default: return AppColors.doraemonBlue;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Animal': return Icons.pets;
      case 'Nature': return Icons.park;
      case 'Weather': return Icons.wb_sunny;
      case 'Human': return Icons.person;
      case 'Emotions': return Icons.sentiment_satisfied;
      case 'Object': return Icons.category_outlined;
      case 'Food': return Icons.restaurant;
      case 'Vehicle': return Icons.directions_car;
      case 'Music': return Icons.music_note;
      case 'Technology': return Icons.computer;
      case 'Sports': return Icons.sports_soccer;
      case 'Work': return Icons.work;
      case 'Magic': return Icons.auto_awesome;
      default: return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(widget.onomatopoeia.category);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: categoryColor,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [categoryColor, categoryColor.withOpacity(0.7)],
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getCategoryIcon(widget.onomatopoeia.category),
                    size: 80,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.onomatopoeia.japanese,
                              style: AppTextStyles.japaneseLarge.copyWith(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: categoryColor,
                              ),
                            ),
                            Text(
                              widget.onomatopoeia.romaji,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : categoryColor,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: categoryColor.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionCard(
                    title: 'Meaning',
                    content: widget.onomatopoeia.meaning,
                    icon: Icons.lightbulb_outline,
                    color: categoryColor,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionCard(
                    title: 'Example Sentence',
                    content: widget.onomatopoeia.exampleSentence,
                    subtitle: widget.onomatopoeia.exampleTranslation,
                    icon: Icons.chat_bubble_outline,
                    color: categoryColor,
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _playAudio,
                      icon: _isLoadingSound 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Icon(_isPlaying ? Icons.stop : Icons.volume_up),
                      label: Text(_isPlaying ? 'Stop Audio' : 'Listen Pronunciation'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: categoryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: _shareOnomatopoeia,
            icon: const Icon(Icons.share),
            label: const Text('Share with Friends'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String content,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w500)),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(subtitle, style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey, fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }
}
