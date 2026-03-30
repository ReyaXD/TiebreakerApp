import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:tiebreaker_app/screen/table_body_decoration.dart';

void main() {
  runApp(const TiebreakerApp());
}

class TiebreakerApp extends StatelessWidget {
  const TiebreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiebreaker App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pinkAccent,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const TiebreakerHome(),
    );
  }
}

class TiebreakerHome extends StatefulWidget {
  const TiebreakerHome({super.key});

  @override
  State<TiebreakerHome> createState() => _TiebreakerHomeState();
}

class _TiebreakerHomeState extends State<TiebreakerHome> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String _result = "";

  // Replace with your actual API key from https://aistudio.google.com/
  final String _apiKey = 'INPUT YOUR API KEY HERE';

  Future<void> _analyzeScenario() async {
    if (_controller.text
        .trim()
        .isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _result = "";
    });

    try {
      // FIX 1: Must be 'gemini-1.5-flash' (2.5 does not exist)
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      final prompt = '''
      Analyze this decision scenario: "${_controller.text}"
      
      I want the response formatted specifically as multiple Markdown tables:
      
      1. ### 📊 Pros & Cons Table
      | Option | Pros | Cons |
      |---|---|---|
         
      2. ### 🧩 SWOT Analysis Table
      | SWOT Category | Details |
      |---|---|
      | **Strengths** | |
      | **Weaknesses** | |
      | **Opportunities** | |
      | **Threats** | |

      3. ### 📈 Comparison Table
      | Metric | Option A | Option B |
      |---|---|---|

      4. ### ⚖️ The Tiebreaker Verdict
      Provide a clear 2-sentence final recommendation here.

      Please use standard Markdown table syntax.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      setState(() {
        _result = response.text ?? "No analysis generated.";
      });
    } catch (e) {
      setState(() {
        _result =
        "## ⚠️ Error\nFailed to reach AI. Ensure your API Key is active.\n\n`$e`";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('⚖️ Tiebreaker Table Analysis'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigoAccent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: TextField(
                controller: _controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Enter your dilemma...',
                  hintText: 'Should I buy a house or rent?',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _analyzeScenario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: _isLoading
                    ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.table_chart),
                label: Text(
                    _isLoading ? 'Generating Tables...' : 'Analyze with SWOT'),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.indigo.withOpacity(0.2)),
                ),
                child: _result.isEmpty && !_isLoading
                    ? const Center(
                    child: Text("Results will be presented in tables here."))
                    : Markdown(
                  data: _result,
                  selectable: true,
                  // FIX 2: Fixed the syntax error and incorrect property names
                  styleSheet: MarkdownStyleSheet(
                    tableBorder: TableBorder.all(
                      color: Colors.grey,
                      width: 1,
                    ),
                    tableCellsPadding: const EdgeInsets.all(8.0),
                    tableCellsDecoration: BoxDecoration(
                      color: Colors.white,
                    ),
                    h3: const TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.bold,
                      height: 2.0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}