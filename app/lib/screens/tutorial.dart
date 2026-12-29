import 'package:flutter/material.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key, required this.title});

  final String title;

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  int _currentStep = 0;


  final List<String> tutorialTexts = [
  'Each player is given a secret genre.\n\nYou have 60 seconds to write one sentence that fits your genre.\n\nOne player is the Impostor.',
  'All sentences are combined into one story.\n\nAn AI arranges them to flow naturally.\n\nOne line will feel off.',
  'Read the story.\nDiscuss with your friends.\n\nVote for the line that does not belong.\n\nFind the Impostor.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              tutorialTexts[_currentStep],
              textAlign: TextAlign.center,
              style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(tutorialTexts.length, (index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                  _currentStep = index;
                  });
                },
                child: Container( //Circular buttons for user to move through text
                  margin: const EdgeInsets.all(6),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentStep == index ? Colors.black : Colors.grey,
                  ),
                ),
              );
            }),
            ),
            const SizedBox(height: 20),
            _currentStep < tutorialTexts.length - 1
              ? FloatingActionButton(
              onPressed: () {
              setState(() {
                _currentStep++;
              });
            },
            child: const Icon(Icons.arrow_forward), //forward button for user to move through text
          )
          : ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Play'),
          ),
          ],
        ),
      ),
    );
  }
}
