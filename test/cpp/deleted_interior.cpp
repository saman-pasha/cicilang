// A DELETE OF A POINTER INTO THE MIDDLE OF NEW MEMORY (1.6.128; the rule of whole copies, 1.6.126, in C++): q is no copy of p's
// value, so `delete[] q' would hand the allocation function a pointer that it never gave -- refused; a copy of p as it
// is, `int *r = p; delete[] r;', and a cast of it are p's very value (test/cpp/run/vslotorder.cpp, wholecopiescpp.cpp)
int main() {
    int *p = new int[4];
    int *q = p + 1;
    delete[] q;
    return 0;
}
