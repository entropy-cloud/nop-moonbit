/// In-package insertion sort. The builtin Array::sort / sort_by showed a
/// mis-sorting repro on this toolchain (blackbox-test context, 4-element
/// String arrays left unsorted); the fingerprint canonical order is a
/// byte-stability contract, so the module carries its own deterministic
/// in-place sort instead of relying on the builtin.

///|
pub fn[T] insertion_sort(arr : Array[T], cmp : (T, T) -> Int32) -> Unit {
  let n = arr.length()
  let mut i = 1
  while i < n {
    let key = arr[i]
    let mut j = i - 1
    let mut go = true
    while j >= 0 && go {
      let c = cmp(arr[j], key)
      if c > 0 {
        arr[j + 1] = arr[j]
        j = j - 1
      } else {
        go = false
      }
    }
    arr[j + 1] = key
    i = i + 1
  }
}

///|
pub fn sort_strs(arr : Array[String]) -> Unit {
  insertion_sort(arr, fn(a, b) { string_compare(a, b) })
}
