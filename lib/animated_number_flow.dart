/// A per-digit animated number ticker for Flutter.
///
/// On every value change, only the digits that actually changed move, and they
/// roll vertically: up when the value increases, down when it decreases.
///
///  * [NumberFlow] - the batteries-included widget.
///  * [NumberFlowDefaults] - ready-made `format` helpers and animation defaults.
///  * [formatWithThousands] / [groupThousands] - pure, locale-free formatters.
library;

export 'src/number_flow.dart' show NumberFlow;
export 'src/number_flow_defaults.dart'
    show NumberFlowDefaults, formatWithThousands, groupThousands;
