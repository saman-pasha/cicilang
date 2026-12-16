struct D { int k; ~D() {} };
__attribute__((error("no call"))) void g() noexcept;
int main() { D d{1}; g(); return 0; }
