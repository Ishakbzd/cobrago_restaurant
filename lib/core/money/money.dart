import 'package:equatable/equatable.dart';

class Money extends Equatable {
  const Money({required this.cents, this.currency = 'CAD'});

  final int cents;
  final String currency;

  @override
  List<Object?> get props => [cents, currency];
}
