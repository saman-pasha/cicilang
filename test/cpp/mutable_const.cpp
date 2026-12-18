// a write of a member that is not mutable through a const object, beside a mutable member's (1.6.172): refused in clang++'s words
struct S { int m; mutable int mu; int arr[2]; };
const S cs = {1, 2, {3, 4}};
int main() { cs.mu = 5; cs.arr[1] = 7; return 0; }
