struct D { int h(int k) const & noexcept { return 0; } }; int main() { D d; int k = &D::h; int (D::*p)(int) const & = &D::h; char *z = p; return 0; }
