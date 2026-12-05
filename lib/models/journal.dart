import 'package:dear_self/utils/id.dart';

class Journal {
  final String id;
  final String name;

  Journal(this.name) : id = uuid.v6();

  const Journal._(this.id, this.name);

  Journal copyWith({String? name}) {
    return Journal._(id, name ?? this.name);
  }
}
