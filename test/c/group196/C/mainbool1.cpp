struct S {}; template <class T, class U> constexpr bool same = false; template <class T> constexpr bool same<T, T> = true;
int main() {
  if (sizeof(S) == 2) return __is_empty(S);
  if (sizeof(S) == 3) return same<int, int>;
  if (sizeof(S) == 4) return true;
  return false;
}
