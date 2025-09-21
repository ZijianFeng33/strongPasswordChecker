fn main {
  // 示例 1: 一个简单的弱密码
  let steps1 : Int = @strongPasswordChecker.strong_password_steps("aA1")
  println("Steps for 'aA1': \{steps1}") // 输出: 3 (需要增加3个字符)

  // 示例 2: 包含重复序列的密码
  let steps2 : Int = @strongPasswordChecker.strong_password_steps("111111")
  println("Steps for '111111': \{steps2}") // 输出: 2 (需要两次替换)
}

test "readme example is correct" {
  inspect(@strongPasswordChecker.strong_password_steps("aA1"), content="3")
  inspect(@strongPasswordChecker.strong_password_steps("111111"), content="2")
}