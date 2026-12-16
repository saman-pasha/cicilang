// AN ARRAY FOR A TEMPLATE'S POINTER PARAMETER (1.6.159): its first element's address, a subobject by its element's type, a
// namespace's too, by clang++'s Itanium names
int x; int arr[3];
namespace n { long la[4]; }
template <int *P> int t() { return P == &x; }
template <long *P> int w() { return P == n::la; }
int main() { return t<&x>() + t<arr>() + w<n::la>(); }
