extern "C" int printf(const char *, ...); struct Emp { int id; double pay; };
template <auto Key> struct KeyLess; template <class T, class K, K T::*Key> struct KeyLess<Key> { bool operator()(const T &a, const T &b) const { return a.*Key < b.*Key; } using key_type = K; };
template <class T, class Less> class Tree { unsigned n_ = 0; [[no_unique_address]] Less less_; public: bool cmp(const T &a, const T &b) const { return less_(a, b); } };
int main() { Emp a{1, 5.0}, b{2, 4.0}; Tree<Emp, KeyLess<&Emp::id>> t; Tree<Emp, KeyLess<&Emp::pay>> u; printf("%d %d %zu\n", t.cmp(a, b), u.cmp(a, b), sizeof(KeyLess<&Emp::pay>::key_type)); }
