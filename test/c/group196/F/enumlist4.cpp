enum class C { x }; enum class D { z }; int main() { int n = 3; C c{n}; C d{D::z}; C e(5); return 0; }
