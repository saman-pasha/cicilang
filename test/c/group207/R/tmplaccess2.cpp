// ... and no other template has it: neither a function template nor a class template that the class names not its friend.
class G { int g = 6; template <class T> friend int pk(const G &, T); template <class T> friend struct S; };
template <class T> int pj(const G &x, T) { return x.g; }
template <class T> struct R { static int a(const G &x) { return x.g; } };
int main() { return 0; }
