// DEPENDENT CONSTEXPR MEMBERS WITH NO INITIALIZER (1.6.219)
template <class T> struct Q { static constexpr T e; static constexpr T *p; static constexpr const T a[2]; static constexpr int f; };
int main() { return 0; }
