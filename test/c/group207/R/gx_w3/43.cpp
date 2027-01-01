struct A_42;
bool f_42(A_42 *p_42, A_42 *q_42) { return *p_42 == *q_42; }
struct A_42 { bool operator==(const A_42 &) const; };
