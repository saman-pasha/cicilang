#include <new>
struct D { int k; }; typedef D DD; namespace n { struct Q { int k; }; } struct E : D { int z; };
int main() { D d{1}; d.D::~D(); DD e{2}; e.DD::~DD(); e.D::~D(); n::Q q{1}; q.n::Q::~Q(); D *p = &d; p->D::~D(); p->~D(); E x{{1}, 2}; x.D::~D(); x.E::~E(); return 0; }
