import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

class ClasificacionLugar {
  final String label;
  final double confidence;
  final double secondConfidence;
  final List<double> scores;

  const ClasificacionLugar({
    required this.label,
    required this.confidence,
    required this.secondConfidence,
    required this.scores,
  });
}

class LugarClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  int _inputSize = 224;
  int _outputSize = 6;

  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;

    final options = InterpreterOptions();
    _interpreter = await Interpreter.fromAsset(
      'assets/ml/model_unquant.tflite',
      options: options,
    );
    _interpreter!.allocateTensors();

    final inputTensor = _interpreter!.getInputTensor(0);
    final outputTensor = _interpreter!.getOutputTensor(0);

    final inputShape = inputTensor.shape; // ej. [1,224,224,3]
    final outputShape = outputTensor.shape; // ej. [1,6]

    if (inputShape.length == 4) {
      _inputSize = inputShape[1];
    }

    _outputSize = outputShape.last;

    final rawLabels = await rootBundle.loadString('assets/ml/labels.txt');
    _labels = rawLabels
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map(_cleanLabel)
        .toList();

    if (_labels.length != _outputSize) {
      throw Exception(
        'El número de etiquetas (${_labels.length}) no coincide con la salida del modelo ($_outputSize).',
      );
    }

    _loaded = true;
  }

  Future<ClasificacionLugar?> classifyImage(String imagePath) async {
    await load();

    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('La imagen no existe: $imagePath');
    }

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw Exception('No se pudo decodificar la imagen.');
    }

    final oriented = img.bakeOrientation(decoded);
    final squared = img.copyResizeCropSquare(
      oriented,
      size: _inputSize,
    );

    final inputBuffer = Float32List(_inputSize * _inputSize * 3);
    int offset = 0;

    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = squared.getPixel(x, y);
        inputBuffer[offset++] = pixel.r / 255.0;
        inputBuffer[offset++] = pixel.g / 255.0;
        inputBuffer[offset++] = pixel.b / 255.0;
      }
    }

    final input = inputBuffer.toList().reshape([1, _inputSize, _inputSize, 3]);
    final output = List.filled(_outputSize, 0.0).reshape([1, _outputSize]);

    _interpreter!.run(input, output);

    final rawScores = List<double>.from(
      (output[0] as List).map((e) => (e as num).toDouble()),
    );

    final scores = _normalizeScores(rawScores);

    int bestIndex = 0;
    int secondIndex = 0;

    for (int i = 0; i < scores.length; i++) {
      if (scores[i] > scores[bestIndex]) {
        secondIndex = bestIndex;
        bestIndex = i;
      } else if (i != bestIndex && scores[i] > scores[secondIndex]) {
        secondIndex = i;
      }
    }

    return ClasificacionLugar(
      label: _labels[bestIndex],
      confidence: scores[bestIndex],
      secondConfidence: scores[secondIndex],
      scores: scores,
    );
  }

  List<double> _normalizeScores(List<double> raw) {
    final sum = raw.fold<double>(0, (a, b) => a + b);
    final looksLikeProbabilities =
        raw.every((v) => v >= 0 && v <= 1) && sum > 0.90 && sum < 1.10;

    if (looksLikeProbabilities) {
      return raw;
    }

    final maxVal = raw.reduce(math.max);
    final exp = raw.map((v) => math.exp(v - maxVal)).toList();
    final denom = exp.fold<double>(0, (a, b) => a + b);

    return exp.map((e) => e / denom).toList();
  }

  String _cleanLabel(String line) {
    return line.replaceFirst(RegExp(r'^\d+\s+'), '').trim();
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _loaded = false;
  }
}