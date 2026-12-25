struct O { struct I; I *p; class J { public: struct K; }; };
int k(O::I &r) { return r.z; }
int k2(O::J::K *r) { return r->z; }
int last() { return u1; }
