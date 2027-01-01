struct D { int h(int k) const & noexcept { return k; } }; int (D::*p)(int) const & = &D::h; int f(int (D::*p)(int) const &) { D d; return (d.*p)(0); } int main() { D d; return (d.*p)(0) + f(&D::h); }
