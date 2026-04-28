class BreedPrediction {
  final String breed;
  final double confidence;

  BreedPrediction({required this.breed, required this.confidence});

  factory BreedPrediction.fromJson(Map<String, dynamic> j) =>
      BreedPrediction(
        breed:      j['breed'],
        confidence: j['confidence'].toDouble(),
      );
}

class Prediction {
  final int?     id;
  final String   animalType;
  final String   origin;
  final String   breed;
  final double   breedConf;
  final List<BreedPrediction> top3Breeds;
  final String   lsdResult;
  final double   lsdConf;
  final bool     lsdDetected;
  final String   imagePath;
  final DateTime scannedAt;

  Prediction({
    this.id,
    required this.animalType,
    required this.origin,
    required this.breed,
    required this.breedConf,
    required this.top3Breeds,
    required this.lsdResult,
    required this.lsdConf,
    required this.lsdDetected,
    required this.imagePath,
    required this.scannedAt,
  });

  factory Prediction.fromJson(Map<String, dynamic> j, String imagePath) {
    return Prediction(
      animalType:  j['animal_type'],
      origin:      j['origin'],
      breed:       j['breed'],
      breedConf:   j['breed_conf'].toDouble(),
      top3Breeds:  (j['top3_breeds'] as List)
                       .map((e) => BreedPrediction.fromJson(e))
                       .toList(),
      lsdResult:   j['lsd_result'],
      lsdConf:     j['lsd_conf'].toDouble(),
      lsdDetected: j['lsd_detected'],
      imagePath:   imagePath,
      scannedAt:   DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'animal_type':  animalType,
    'origin':       origin,
    'breed':        breed,
    'breed_conf':   breedConf,
    'lsd_result':   lsdResult,
    'lsd_conf':     lsdConf,
    'lsd_detected': lsdDetected ? 1 : 0,
    'image_path':   imagePath,
    'scanned_at':   scannedAt.toIso8601String(),
  };
}