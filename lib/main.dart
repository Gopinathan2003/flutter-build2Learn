import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const VoiceExpenseTrackerApp());
}

class VoiceExpenseTrackerApp extends StatelessWidget {
  const VoiceExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Expense Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const VoiceExpenseTrackerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class VoiceExpenseTrackerScreen extends StatefulWidget {
  const VoiceExpenseTrackerScreen({super.key});

  @override
  State<VoiceExpenseTrackerScreen> createState() =>
      _VoiceExpenseTrackerScreenState();
}

class _VoiceExpenseTrackerScreenState
    extends State<VoiceExpenseTrackerScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';
  List<String> _allRecognizedTexts = []; // Store all recognized texts
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
  }

  Future<void> _initializeSpeech() async {
    // Request microphone permission first
    var status = await Permission.microphone.request();
    if (status.isDenied) {
      _showErrorDialog('Microphone permission is required for speech recognition.');
      return;
    }

    bool available = await _speech.initialize(
      onStatus: (status) {
        if (mounted) {
          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isListening = false;
            });
            // Save the recognized text when done
            if (_recognizedText.isNotEmpty) {
              _saveRecognizedText(_recognizedText);
            }
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            _isListening = false;
          });
          _showErrorDialog('Error: ${error.errorMsg}');
        }
      },
    );

    if (mounted) {
      setState(() {
        _speechAvailable = available;
      });
    }

    if (!available) {
      _showErrorDialog('Speech recognition is not available on this device.');
    }
  }

  void _saveRecognizedText(String text) {
    if (text.trim().isNotEmpty) {
      setState(() {
        _allRecognizedTexts.insert(0, text.trim()); // Add to beginning of list
      });
    }
  }

  Future<void> _startListening() async {
    if (_isListening) return;

    // Check and request microphone permission
    var status = await Permission.microphone.status;
    if (status.isDenied) {
      status = await Permission.microphone.request();
      if (status.isDenied) {
        _showErrorDialog('Microphone permission is required. Please enable it in settings.');
        return;
      }
    }

    if (status.isPermanentlyDenied) {
      _showErrorDialog('Microphone permission is permanently denied. Please enable it in app settings.');
      return;
    }

    // Initialize speech recognition if not already done
    if (!_speechAvailable) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (mounted) {
            if (status == 'done' || status == 'notListening') {
              setState(() {
                _isListening = false;
              });
              if (_recognizedText.isNotEmpty) {
                _saveRecognizedText(_recognizedText);
              }
            }
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
            _showErrorDialog('Error: ${error.errorMsg}');
          }
        },
      );

      if (!available) {
        _showErrorDialog('Speech recognition is not available.');
        return;
      }

      if (mounted) {
        setState(() {
          _speechAvailable = true;
        });
      }
    }

    // Start listening
    if (mounted) {
      setState(() {
        _isListening = true;
        _recognizedText = '';
      });

      await _speech.listen(
        onResult: (result) {
          if (mounted) {
            setState(() {
              _recognizedText = result.recognizedWords;
            });

            if (result.finalResult) {
              setState(() {
                _isListening = false;
              });
              if (result.recognizedWords.trim().isNotEmpty) {
                _saveRecognizedText(result.recognizedWords);
                _showRecognizedTextDialog(result.recognizedWords);
              }
            }
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        cancelOnError: false,
      );
    }
  }

  Future<void> _stopListening() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
        });

        if (_recognizedText.trim().isNotEmpty) {
          _saveRecognizedText(_recognizedText);
          _showRecognizedTextDialog(_recognizedText);
        }
      }
    }
  }

  void _showRecognizedTextDialog(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Recognized Text'),
          content: Text(text.isEmpty ? 'No speech detected' : text),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Expense Tracker'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 40),
          // Center the mic button section
          Center(
            child: Column(
              children: [
            // Large circular mic button
            GestureDetector(
              onTap: () {
                if (_isListening) {
                  _stopListening();
                } else {
                  _startListening();
                }
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening ? Colors.red : Colors.blue,
                  boxShadow: [
                    BoxShadow(
                      color: (_isListening ? Colors.red : Colors.blue)
                          .withOpacity(0.3),
                      spreadRadius: 5,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_none,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Status text
            Text(
              _isListening ? 'Listening...' : 'Tap to speak',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Show current recognition while listening
          if (_isListening && _recognizedText.isNotEmpty) ...[
            Center(
              child: Column(
                children: [
                  const Text(
                    'Recognizing...',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Text(
                        _recognizedText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          // Recognized texts display section (always visible)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recognized Text:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Display all recognized texts
          Expanded(
            child: _allRecognizedTexts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'No speech recorded yet.\nTap the mic button to start.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _allRecognizedTexts.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _allRecognizedTexts[index],
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              color: Colors.red,
                              onPressed: () {
                                setState(() {
                                  _allRecognizedTexts.removeAt(index);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }
}

