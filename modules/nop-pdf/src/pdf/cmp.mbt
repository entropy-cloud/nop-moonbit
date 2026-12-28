// extract/cmp text-block comparators (Closed Adjudication (a)). Upstream
// citations (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): extract/cmp/
// {YDiffBasedTextBlockComparator,LineBasedTextBlockComparator,
// VOverlapBasedBlockComparator,TLBasedTextBlockComparator}.java — Java
// Comparator classes projected to compare functions returning Int.

///|
fn bounding_of(base : BlockBase) -> Rectangle? {
  base.view_bounding
}

///|
/// Upstream TLBasedTextBlockComparator.java L15 compare: 先比较 Top（直接数值），
/// 再比较 Left（直接数值）.
pub fn tl_based_compare(o1 : TextBlock, o2 : TextBlock) -> Int32 {
  match (bounding_of(o1.base), bounding_of(o2.base)) {
    (Some(r1), Some(r2)) => {
      if r1.get_top() < r2.get_top() {
        return -1
      }
      if r1.get_top() > r2.get_top() {
        return 1
      }
      if r1.get_left() < r2.get_left() {
        return -1
      }
      if r1.get_left() > r2.get_left() {
        return 1
      }
      0
    }
    _ => 0
  }
}

///|
/// Upstream YDiffBasedTextBlockComparator.java L22 compare: 先比较 Top（差绝对
/// 值 ≤ maxYDiff 视为相等），再比较 Left.
pub(all) struct YDiffBasedTextBlockComparator {
  max_y_diff : Double
}

///|
/// Upstream default maxYDiff = 1.
pub fn YDiffBasedTextBlockComparator::new() -> YDiffBasedTextBlockComparator {
  { max_y_diff: 1.0, }
}

///|
pub fn YDiffBasedTextBlockComparator::of_diff(
  max_y_diff : Double,
) -> YDiffBasedTextBlockComparator {
  { max_y_diff, }
}

///|
pub fn YDiffBasedTextBlockComparator::compare(
  self : YDiffBasedTextBlockComparator,
  o1 : TextBlock,
  o2 : TextBlock,
) -> Int32 {
  match (bounding_of(o1.base), bounding_of(o2.base)) {
    (Some(r1), Some(r2)) => {
      let dy = r1.get_top() - r2.get_top()
      if dy < 0.0 - self.max_y_diff {
        return -1
      }
      if dy > self.max_y_diff {
        return 1
      }
      let dx = r1.get_left() - r2.get_left()
      if dx < 0.0 {
        return -1
      }
      if dx > 0.0 {
        return 1
      }
      0
    }
    _ => 0
  }
}

///|
/// Upstream LineBasedTextBlockComparator.java L43 cmp: block1 中线以上（minY+h/2
/// ≤ o2.minY）→ 小于；中线以下 → 大于；否则按 Left.
pub fn line_based_compare(block1 : TextBlock, block2 : TextBlock) -> Int32 {
  match (bounding_of(block1.base), bounding_of(block2.base)) {
    (Some(rect1), Some(rect2)) => {
      if rect1.get_top() + rect1.height / 2.0 <= rect2.get_top() {
        return -1
      }
      if rect1.get_top() >= rect2.get_top() + rect2.height / 2.0 {
        return 1
      }
      if rect1.get_left() < rect2.get_left() {
        return -1
      }
      if rect1.get_left() > rect2.get_left() {
        return 1
      }
      0
    }
    _ => 0
  }
}

///|
/// Upstream VOverlapBasedBlockComparator.java L30 compare (minOverlapRatio
/// default 0.2): y 完全不重叠 → 直接序；y 重叠比双低 → 按 minY；否则按 minX.
pub(all) struct VOverlapBasedBlockComparator {
  min_overlap_ratio : Double
}

///|
pub fn VOverlapBasedBlockComparator::new() -> VOverlapBasedBlockComparator {
  { min_overlap_ratio: 0.2, }
}

///|
pub fn VOverlapBasedBlockComparator::of_ratio(
  min_overlap_ratio : Double,
) -> VOverlapBasedBlockComparator {
  { min_overlap_ratio, }
}

///|
pub fn VOverlapBasedBlockComparator::compare(
  self : VOverlapBasedBlockComparator,
  block1 : TextBlock,
  block2 : TextBlock,
) -> Int32 {
  match (bounding_of(block1.base), bounding_of(block2.base)) {
    (Some(rect1), Some(rect2)) => {
      // 处理y方向完全不重叠的情况
      if rect1.get_bottom() < rect2.get_top() {
        return -1
      }
      if rect1.get_top() > rect2.get_bottom() {
        return 1
      }
      // 计算y方向的重叠（区间y坐标必须用getTop，此前误用minX导致轴向混淆——
      // 上游 L39-44 修正注释镜像：Rectangle2D.intersect 于 (0,minY,100,h) 带）
      let overlap_top = fmax(rect1.get_top(), rect2.get_top())
      let overlap_bottom = fmin(rect1.get_bottom(), rect2.get_bottom())
      let overlap_height = fmax(overlap_bottom - overlap_top, 0.0)
      let ratio1 = overlap_height / rect1.height
      let ratio2 = overlap_height / rect2.height
      // y方向重叠较小
      if ratio1 < self.min_overlap_ratio && ratio2 < self.min_overlap_ratio {
        if rect1.get_top() < rect2.get_top() {
          return -1
        }
        if rect1.get_top() > rect2.get_top() {
          return 1
        }
        return 0
      }
      // 根据x排序
      if rect1.get_left() < rect2.get_left() {
        return -1
      }
      if rect1.get_left() > rect2.get_left() {
        return 1
      }
      0
    }
    _ => 0
  }
}
