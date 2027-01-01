struct S { union Un { enum Uk { U1 = 3 } k; int i; } u; struct V { enum Vk { V1 = 4 } v; } w; }; int main() { S s; s.u.k = S::Un::U1; s.w.v = S::V::V1; S::Un q = s.u; return s.u.i + s.w.v + q.k; }
