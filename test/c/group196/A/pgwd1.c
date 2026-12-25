/* pragmas that are not well formed, in the words of clang's handlers (1.6.218) */
#pragma unused
#pragma unused()
#pragma unused(3)
#pragma unused(x
#pragma unused(x,)
#pragma unused(x) y
#pragma ms_struct
#pragma ms_struct on x
#pragma ms_struct foo
#pragma ms_struct 3
#pragma options
#pragma options align
#pragma options align=
#pragma options align=foo
#pragma options foo=1
#pragma options align=reset
#pragma align
#pragma align=foo
#pragma align packed
#pragma align(packed)
#pragma weak
#pragma weak 3
#pragma weak int
#pragma redefine_extname
#pragma redefine_extname 3
#pragma redefine_extname a
#pragma redefine_extname a 3
#pragma clang optimize
#pragma clang optimize foo
#pragma clang optimize 3
#pragma clang optimize on x
#pragma GCC ivdep
#pragma GCC optimize ("O3")
#pragma GCC push_options
#pragma GCC target ("avx2")
#pragma GCC reset_options
#pragma GCC pch_preprocess "x"
#pragma GCC java_exceptions
#pragma clang fp
#pragma clang fp contract
#pragma clang fp contract(foo)
#pragma clang fp contract(fast
#pragma clang fp contract(fast) x
#pragma clang fp foo(bar)
#pragma clang fp reassociate(foo)
#pragma clang fp exceptions(foo)
#pragma clang section
#pragma clang section text
#pragma clang section foo="x"
#pragma clang assume_nonnull
#pragma clang assume_nonnull foo
#pragma clang assume_nonnull end
#pragma clang arc_cf_code_audited
#pragma clang arc_cf_code_audited foo
#pragma clang arc_cf_code_audited end
#pragma clang max_tokens_here
#pragma clang max_tokens_here 1
#pragma clang max_tokens_here x
#pragma clang riscv intrinsic vector
#pragma clang include_instead("x")
#pragma clang include_instead
#pragma clang header_unsafe
#pragma clang unsafe_buffer_usage
#pragma clang unsafe_buffer_usage foo
#pragma clang unsafe_buffer_usage end
#pragma clang __endian_foo
#pragma clang abi_tag
#pragma clang x
#pragma GCC x
#pragma GCC warning
#pragma GCC warning foo
#pragma GCC warning "a" b
#pragma GCC warning("a"
#pragma GCC warning L"a"
#pragma GCC warning ("a") x
#pragma GCC error
#pragma GCC error foo
#pragma GCC error "a" b
#pragma GCC error("a")
#pragma GCC error("a" "b")
#pragma clang warning "x"
#pragma clang error "x"
#pragma message
#pragma message foo
#pragma message("a"
#pragma message("a") b
#pragma message "a" b
#pragma message u8"a"
#pragma message()
#pragma message(foo)
#pragma message("a", "b")
#pragma omp parallel
#pragma omp
#pragma acc
#pragma warning(disable: 4)
#pragma warning
#pragma region x
#pragma once x
#pragma STDC
#pragma STDC FP_CONTRACT
#pragma STDC FP_CONTRACT on
#pragma STDC FENV_ACCESS ON
#pragma STDC FENV_ACCESS ON x
#pragma STDC FENV_ACCESS OFF x
#pragma STDC FENV_ROUND
#pragma STDC FENV_ROUND FE_NO
#pragma STDC FENV_ROUND FE_UPWARD x
#pragma STDC FENV_ROUND FE_UPWARD
#pragma STDC CX_LIMITED_RANGE ON
#pragma STDC CX_LIMITED_RANGE ON x
#pragma STDC FENV_DEC_ROUND x
#pragma STDC FP_CONTRACT ON x
#pragma STDC FP_CONTRACT ON 3
#pragma STDC FP_CONTRACT ON ;
#pragma fenv_access (on)
#pragma fp_contract (on)
#pragma fp_contract
#pragma ident "x"
#pragma export_file_scope_asm
#pragma export on
#pragma extern_model foo
#pragma init_seg(lib)
#pragma vtordisp(1)
#pragma pointers_to_members
#pragma section("x")
#pragma strict_gs_check(on)
#pragma function(memset)
#pragma intrinsic(memset)
#pragma alloc_text(a, b)
#pragma clang deprecated
#pragma clang deprecated(X)
#pragma clang deprecated(X
#pragma clang restrict_expansion
#pragma clang final
#pragma clang final(X)
#pragma clang section 3
#pragma weak a = 3
#pragma weak a b
#pragma weak a, b
#pragma clang section text=x
#pragma clang loop
#pragma clang loop nope
#pragma clang loop unroll
#pragma clang optimize off x
#pragma float_control
#pragma float_control(x)
#pragma float_control(push, on)
#pragma float_control(pop)
#pragma float_control(push) x
#pragma clang __debug
#pragma clang __debug foo
int main(void) { return 0; }
