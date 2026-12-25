// a comparison operator defaulted before C++20 (1.6.214)
struct E_1 { int a_1; bool operator==(const E_1 &) const = default; };
struct E_2 { int a_2; friend bool operator==(const E_2 &, const E_2 &) = default; };
struct E_3 { int a_3; bool operator==(const E_3 &) const; }; bool E_3::operator==(const E_3 &) const = default;
struct E_4 { int a_4; bool operator!=(const E_4 &) const = default; bool operator==(const E_4 &) const = default;
 bool operator<(const E_4 &) const = default; };
struct E_5 { E_5() = default; E_5(const E_5 &) = default; bool operator==(const E_5 &) const = delete; };
