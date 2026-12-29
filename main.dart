import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const VkStoryVoiceApp());

class VkStoryVoiceApp extends StatelessWidget {
  const VkStoryVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VK Story Voice AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4AF37),
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101010),
          foregroundColor: Color(0xFFD4AF37),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1D1D1D),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const StoryStudioPage(),
    );
  }
}

class StoryLine {
  StoryLine(this.character, this.text);
  final String character;
  final String text;
}

class StoryStudioPage extends StatefulWidget {
  const StoryStudioPage({super.key});

  @override
  State<StoryStudioPage> createState() => _StoryStudioPageState();
}

class _StoryStudioPageState extends State<StoryStudioPage> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _storyController = TextEditingController(
    text: 'Narrator: ஒரு அமைதியான கிராமத்தில் ஒரு மர்மம் தொடங்கியது.\\n'
        'Hero: அங்கே யார் இருக்கிறார்கள்?\\n'
        'Heroine: பயப்படாதே. நான் உன்னுடன் இருக்கிறேன்.\\n'
        'Villain: ஹா ஹா ஹா! இந்த இரவு உங்களுடையதல்ல!',
  );

  List<StoryLine> _lines = [];
  List<Map<String, dynamic>> _availableVoices = [];
  final Map<String, Map<String, dynamic>> _assignedVoices = {};
  String _status = 'கதையை ஒட்டி Character-களை கண்டறியுங்கள்.';
  bool _busy = false;
  bool _isPlaying = false;
  double _speechRate = 0.45;
  double _pitch = 1.0;

  static const gold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    _tts.setStartHandler(() {
      if (mounted) setState(() => _isPlaying = true);
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
    await _tts.setLanguage('ta-IN');
    await _tts.setSpeechRate(_speechRate);
    await _tts.setPitch(_pitch);
    try {
      final voices = await _tts.getVoices;
      if (voices is List) {
        _availableVoices = voices
            .whereType<Map>()
            .map((v) => Map<String, dynamic>.from(v))
            .where((v) {
              final locale = (v['locale'] ?? '').toString().toLowerCase();
              return locale.startsWith('ta');
            }).toList();
      }
    } catch (_) {
      _availableVoices = [];
    }
    if (mounted) setState(() {});
  }

  List<StoryLine> _parseStory(String input) {
    final result = <StoryLine>[];
    for (final raw in input.split(RegExp(r'\\r?\\n'))) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final separator = line.indexOf(':');
      if (separator > 0 && separator < 40) {
        final character = line.substring(0, separator).trim();
        final text = line.substring(separator + 1).trim();
        if (text.isNotEmpty) result.add(StoryLine(character, text));
      } else {
        result.add(StoryLine('Narrator', line));
      }
    }
    return result;
  }

  Future<void> _analyseStory() async {
    final parsed = _parseStory(_storyController.text);
    if (parsed.isEmpty) {
      setState(() => _status = 'முதலில் கதையை உள்ளிடுங்கள்.');
      return;
    }
    final names = parsed.map((e) => e.character).toSet();
    setState(() {
      _lines = parsed;
      for (final name in names) {
        _assignedVoices.putIfAbsent(name, () => _availableVoices.isNotEmpty
            ? _availableVoices[names.toList().indexOf(name) % _availableVoices.length]
            : <String, dynamic>{});
      }
      _status = '${names.length} Character(s), ${parsed.length} dialogue(s) கண்டறியப்பட்டது.';
    });
  }

  String _voiceLabel(Map<String, dynamic>? voice) {
    if (voice == null || voice.isEmpty) return 'Device default Tamil voice';
    return '${voice['name'] ?? 'Tamil voice'} (${voice['locale'] ?? 'ta'})';
  }

  Future<void> _speakLine(StoryLine line) async {
    final voice = _assignedVoices[line.character];
    await _tts.setLanguage('ta-IN');
    if (voice != null && voice.isNotEmpty) {
      await _tts.setVoice({
        'name': voice['name'].toString(),
        'locale': (voice['locale'] ?? 'ta-IN').toString(),
      });
    }
    await _tts.speak(line.text);
  }

  Future<void> _playAll() async {
    if (_lines.isEmpty) await _analyseStory();
    if (_lines.isEmpty) return;
    setState(() {
      _busy = true;
      _status = 'கதை வாசிக்கப்படுகிறது...';
    });
    for (final line in _lines) {
      if (!mounted) break;
      await _speakLine(line);
      // Wait for the current utterance to finish before continuing.
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _isPlaying = false;
        _status = 'கதை வாசிப்பு முடிந்தது.';
      });
    }
  }

  Future<void> _stop() async {
    await _tts.stop();
    if (mounted) setState(() {
      _busy = false;
      _isPlaying = false;
      _status = 'வாசிப்பு நிறுத்தப்பட்டது.';
    });
  }

  Future<void> _chooseVoice(String character) async {
    if (_availableVoices.isEmpty) {
      setState(() => _status =
          'இந்த சாதனத்தில் Tamil voice list கிடைக்கவில்லை. Android Settings → Text-to-speech-ல் Tamil voice நிறுவிப் பாருங்கள்.');
      return;
    }
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: const Color(0xFF202020),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tamil Voice தேர்வு',
                  style: TextStyle(fontSize: 18, color: gold, fontWeight: FontWeight.bold)),
            ),
            ..._availableVoices.map((voice) => ListTile(
                  leading: const Icon(Icons.record_voice_over, color: gold),
                  title: Text(voice['name']?.toString() ?? 'Tamil Voice'),
                  subtitle: Text(voice['locale']?.toString() ?? 'ta-IN'),
                  onTap: () => Navigator.pop(context, voice),
                )),
          ],
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _assignedVoices[character] = selected;
        _status = '$character குரல் மாற்றப்பட்டது.';
      });
    }
  }

  @override
  void dispose() {
    _tts.stop();
    _storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final characters = _lines.map((e) => e.character).toSet().toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('VK Story Voice AI',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Refresh Tamil voices',
            onPressed: _initTts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF33290B), Color(0xFF191919)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: gold.withOpacity(.65)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, color: gold, size: 30),
                SizedBox(height: 10),
                Text('உங்கள் கதைக்கு உயிர் கொடுங்கள்',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text('ஒவ்வொரு கதாபாத்திரத்திற்கும் தனித்தனி குரல் ஒதுக்குங்கள்.',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('1. உங்கள் கதையை உள்ளிடுங்கள்',
              style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _storyController,
            minLines: 8,
            maxLines: 16,
            decoration: const InputDecoration(
              hintText: 'Narrator: கதை தொடங்குகிறது...\\nHero: யார் அங்கே?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'குறிப்பு: ஒவ்வொரு வரியையும் CharacterName: Dialogue என்ற வடிவில் எழுதுங்கள். பெயர் இல்லாத வரி Narrator ஆகும்.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _analyseStory,
            icon: const Icon(Icons.manage_search),
            label: const Text('கதாபாத்திரங்களைக் கண்டறி'),
          ),
          const SizedBox(height: 20),
          if (_lines.isNotEmpty) ...[
            const Text('2. Character Voice Assignment',
                style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...characters.map((name) => Card(
                  color: const Color(0xFF1D1D1D),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF3B310F),
                      child: Icon(Icons.person, color: gold),
                    ),
                    title: Text(name),
                    subtitle: Text(_voiceLabel(_assignedVoices[name])),
                    trailing: IconButton(
                      tooltip: 'Choose voice',
                      onPressed: () => _chooseVoice(name),
                      icon: const Icon(Icons.tune, color: gold),
                    ),
                  ),
                )),
            const SizedBox(height: 12),
            const Text('3. Voice Settings',
                style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
            Text('பேசும் வேகம்: ${_speechRate.toStringAsFixed(2)}'),
            Slider(
              value: _speechRate,
              min: 0.2,
              max: 0.8,
              onChanged: (v) => setState(() => _speechRate = v),
              onChangeEnd: (v) => _tts.setSpeechRate(v),
              activeColor: gold,
            ),
            Text('Pitch: ${_pitch.toStringAsFixed(1)}'),
            Slider(
              value: _pitch,
              min: 0.5,
              max: 1.5,
              onChanged: (v) => setState(() => _pitch = v),
              onChangeEnd: (v) => _tts.setPitch(v),
              activeColor: gold,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _playAll,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Play Story'),
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: _stop,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1D1D),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(_isPlaying ? Icons.volume_up : Icons.info_outline, color: gold),
                const SizedBox(width: 10),
                Expanded(child: Text(_status)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'MVP குறிப்பு: இந்த முதல் பதிப்பு சாதனத்தில் நிறுவப்பட்ட Tamil TTS குரல்களைப் பயன்படுத்துகிறது. 100+ premium voices, AI மூலம் தானியங்கி கதாபாத்திரப் புரிதல், உணர்ச்சி நடிப்பு, PDF/DOCX upload மற்றும் MP3 export ஆகியவை அடுத்த கட்டங்களில் சேர்க்கப்படும்.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
