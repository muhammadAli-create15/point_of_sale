import 'package:intl/intl.dart';

final ugxFormatter = NumberFormat("#,##0", "en_US");

String formatUGX(num amount) => "UGX ${ugxFormatter.format(amount)}";
