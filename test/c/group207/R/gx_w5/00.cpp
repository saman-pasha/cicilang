struct S { static constexpr int arr[] = {1, 2, 3}; static constexpr int k = 2; }; struct D : S { static constexpr int a1 = arr[1]; }; static_assert(D::a1 == 2);
