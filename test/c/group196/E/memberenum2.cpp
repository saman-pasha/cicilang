struct Event { enum Kind { Start, Tick, Stop } kind; int n; int f() const { return kind == Tick ? n : 0; } }; enum E2 { A, B }; struct W { E2 e; enum class Sc { u, v } s; };
Event g{Event::Tick, 7}, ga[] = {{Event::Tick, 1}, {Event::Stop, 2}}; W w = {B, W::Sc::v};
int main() { Event st{Event::Tick, 5}; return st.f() * 10 + g.f() + ga[0].f() + w.e + (int)w.s; }
