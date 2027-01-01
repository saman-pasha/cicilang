int main() {
    union { unsigned lo : 4; unsigned hi; };
    hi = 0; lo = 9;
    auto f = [lo] { return lo; };
    return (int)f();
}
