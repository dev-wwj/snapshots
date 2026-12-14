import 'dart:ui';

/// Maps a point in the unit square onto the original-photo quad.
///
/// Corners are top-left, top-right, bottom-right, bottom-left. The unit square
/// is the OpenCV rectangle, so a text box on that rectangle lands back on the
/// photo where the glyphs were.
class QuadMap {
  const QuadMap._();

  static Offset unitToQuad(Offset unit, List<Offset> quad) {
    final h = homography(quad);
    final x = unit.dx;
    final y = unit.dy;
    final w = h[6] * x + h[7] * y + 1;
    if (w == 0) return quad.first;
    return Offset(
      (h[0] * x + h[1] * y + h[2]) / w,
      (h[3] * x + h[4] * y + h[5]) / w,
    );
  }

  /// Projective map from (0,0), (1,0), (1,1), (0,1) onto [quad].
  static List<double> homography(List<Offset> quad) {
    const src = [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)];
    final rows = <List<double>>[];
    final rhs = <double>[];
    for (var i = 0; i < 4; i++) {
      final x = src[i].dx;
      final y = src[i].dy;
      final u = quad[i].dx;
      final v = quad[i].dy;
      rows.add([x, y, 1, 0, 0, 0, -u * x, -u * y]);
      rhs.add(u);
      rows.add([0, 0, 0, x, y, 1, -v * x, -v * y]);
      rhs.add(v);
    }
    return _solve(rows, rhs);
  }

  static List<double> _solve(List<List<double>> a, List<double> b) {
    final n = b.length;
    final m = [
      for (var i = 0; i < n; i++) [...a[i], b[i]],
    ];
    for (var col = 0; col < n; col++) {
      var pivot = col;
      for (var row = col + 1; row < n; row++) {
        if (m[row][col].abs() > m[pivot][col].abs()) pivot = row;
      }
      if (m[pivot][col].abs() < 1e-12) {
        throw StateError('Selection quad is degenerate');
      }
      final hold = m[col];
      m[col] = m[pivot];
      m[pivot] = hold;
      final div = m[col][col];
      for (var c = col; c <= n; c++) {
        m[col][c] /= div;
      }
      for (var row = 0; row < n; row++) {
        if (row == col) continue;
        final factor = m[row][col];
        for (var c = col; c <= n; c++) {
          m[row][c] -= factor * m[col][c];
        }
      }
    }
    return [for (var i = 0; i < n; i++) m[i][n]];
  }
}
