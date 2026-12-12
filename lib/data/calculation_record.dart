class CalculationRecord {
  final int? id;
  final double a;
  final double b;
  final double sum;
  final double a3;
  final double term1;
  final double term2;
  final double b3;
  final double cubeOfSum;
  final double expansionSum;
  final String createdAt;

  const CalculationRecord({
    this.id,
    required this.a,
    required this.b,
    required this.sum,
    required this.a3,
    required this.term1,
    required this.term2,
    required this.b3,
    required this.cubeOfSum,
    required this.expansionSum,
    required this.createdAt,
  });

  // Преобразует объект в Map для записи в таблицу SQLite
  Map<String, Object?> toMap() {
    return {
      'a': a,
      'b': b,
      'sum_value': sum,
      'a3': a3,
      'term1': term1,
      'term2': term2,
      'b3': b3,
      'cube_of_sum': cubeOfSum,
      'expansion_sum': expansionSum,
      'created_at': createdAt,
    };
  }

  // Создаёт объект модели из строки, полученной из SQLite
  factory CalculationRecord.fromMap(Map<String, Object?> map) {
    return CalculationRecord(
      id: map['id'] as int?,
      a: (map['a'] as num).toDouble(),
      b: (map['b'] as num).toDouble(),
      sum: (map['sum_value'] as num).toDouble(),
      a3: (map['a3'] as num).toDouble(),
      term1: (map['term1'] as num).toDouble(),
      term2: (map['term2'] as num).toDouble(),
      b3: (map['b3'] as num).toDouble(),
      cubeOfSum: (map['cube_of_sum'] as num).toDouble(),
      expansionSum: (map['expansion_sum'] as num).toDouble(),
      createdAt: map['created_at'] as String,
    );
  }

  // Возвращает копию записи с идентификатором, присвоенным базой данных
  CalculationRecord copyWith({int? id}) {
    return CalculationRecord(
      id: id ?? this.id,
      a: a,
      b: b,
      sum: sum,
      a3: a3,
      term1: term1,
      term2: term2,
      b3: b3,
      cubeOfSum: cubeOfSum,
      expansionSum: expansionSum,
      createdAt: createdAt,
    );
  }
}
