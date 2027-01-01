// two user conversions where one class takes the argument by an explicit constructor template alone (1.6.218)
template <class C> struct str { const C *p; str(const C *q) : p(q) {} template <class T> explicit str(const T &t) : p(0) {} };
int st(const str<char> &s) { return 1; } int st(const str<wchar_t> &s) { return 2; } int main() { return st("1") + st(L"1") - 3; }
