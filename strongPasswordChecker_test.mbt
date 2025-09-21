// =============================================================================
// 测试用例
// =============================================================================
test "empty string" {
  inspect(strong_password_steps(""), content="6")
}

test "too short, missing all types" {
  inspect(strong_password_steps("a"), content="5")
  inspect(strong_password_steps("ab"), content="4")
  inspect(strong_password_steps("abc"), content="3")
  inspect(strong_password_steps("abcd"), content="2")
  inspect(strong_password_steps("abcde"), content="2") 
}

test "correct length, missing types" {
  inspect(strong_password_steps("abcdef"), content="2")
  inspect(strong_password_steps("abCdef"), content="1")
  inspect(strong_password_steps("abC1ef"), content="0")
  inspect(strong_password_steps("abC1ef_"), content="0")
}

test "correct length, only repeats" {
  inspect(strong_password_steps("aaaaaa"), content="2")
  inspect(strong_password_steps("aaabbb"), content="2")
  inspect(strong_password_steps("aaab_bb"), content="2")
  inspect(strong_password_steps("aaaaabbbbb"), content="2")
}

test "too long" {
  inspect(strong_password_steps("123456789012345678901"), content="3") 
  inspect(strong_password_steps("12345678901234567890abc"), content="4") 
}

test "too long with repeats and missing types" {
  // n=22, excess=2. missing_types=2 (upper, lower)
  // repeats: 7个长度为3的序列
  // 2次删除可修复2个重复序列，剩余5个重复序列和2个类型缺失
  // 需要 max(5, 2) = 5 次替换
  // 总步数 = 2(删除) + 5(替换) = 7
  inspect(strong_password_steps("0001110001110001110001"), content="7") // 修正：预期为7
}

test "official examples" {
    inspect(strong_password_steps("a"), content="5")
    inspect(strong_password_steps("aA1"), content="3")
    inspect(strong_password_steps("1337C0d3"), content="0")
}