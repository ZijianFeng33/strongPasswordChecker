
/// 代表密码可能较弱的具体原因。
pub enum PasswordIssue {
  TooShort(Int)
  TooLong(Int)
  MissingLowercase
  MissingUppercase
  MissingDigit
  RepeatingSequence
} derive(Show, Eq)

/// 提供密码强度的详细分析。
pub struct PasswordAnalysis {
  steps_needed: Int
  is_strong: Bool
  issues: Array[PasswordIssue]
} derive(Show, Eq)


/// 分析密码强度并返回详细信息
pub fn analyze_password(password: String) -> PasswordAnalysis {
  let n = password.length()
  // Fix: Use iter() to iterate over characters, or convert to array properly
  let chars = password.iter().collect()
  let issues: Array[PasswordIssue] = []

  // 检查长度问题
  if n < 6 {
    issues.push(TooShort(6 - n))
  } else if n > 20 {
    issues.push(TooLong(n - 20))
  }

  // 检查字符类型
  let mut has_lower = false
  let mut has_upper = false
  let mut has_digit = false
  
  for i = 0; i < n; i = i + 1 {
    let c = chars[i]
    if is_lowercase(c) { has_lower = true }
    else if is_uppercase(c) { has_upper = true }
    else if is_digit(c) { has_digit = true }
  }

  if !has_lower { issues.push(MissingLowercase) }
  if !has_upper { issues.push(MissingUppercase) }
  if !has_digit { issues.push(MissingDigit) }

  // 检查重复序列
  let mut has_repeats = false
  let mut i = 0
  while i < n {
    let j = i
    while i < n && chars[i] == chars[j] {
      i += 1
    }
    if i - j >= 3 {
      has_repeats = true
      break // 找到一个即可
    }
  }

  if has_repeats {
    issues.push(RepeatingSequence)
  }

  let steps = strong_password_steps(password)
  let is_strong = steps == 0

  PasswordAnalysis::{
    steps_needed: steps,
    is_strong,
    issues,
  }
}

/// 计算使密码变为强密码所需的最少修改步数。
///
/// 强密码需满足以下所有条件：
/// 1. 长度在 6 到 20 个字符之间。
/// 2. 至少包含一个小写字母、一个大写字母和一个数字。
/// 3. 不包含三个连续的重复字符。
///
/// # 示例
///
/// ## 示例 1: 密码过短且缺少字符类型
/// ```moonbit
///   inspect(strong_password_steps("a"), content="5")
/// ```
///
/// ## 示例 2: 密码仅包含重复字符
/// ```moonbit
///   inspect(strong_password_steps("aaaaaa"), content="2")
/// ```
pub fn strong_password_steps(password: String) -> Int {
  let n = password.length()
  // Fix: Use iter() to iterate over characters, or convert to array properly
  let chars = password.iter().collect()

  // 步骤 1: 初步扫描，识别所有缺陷
  let mut has_lower = false
  let mut has_upper = false
  let mut has_digit = false
  for i = 0; i < n; i = i + 1 {
    let c = chars[i]
    if is_lowercase(c) { has_lower = true } 
    else if is_uppercase(c) { has_upper = true } 
    else if is_digit(c) { has_digit = true }
  }
  let missing_types = (!has_lower).to_int() + (!has_upper).to_int() + (!has_digit).to_int()

  let repeats: Array[Int] = []
  let mut i = 0
  while i < n {
    let j = i
    while i < n && chars[i] == chars[j] {
      i += 1
    }
    if i - j >= 3 {
      repeats.push(i - j)
    }
  }

  // 步骤 2: 根据密码长度应用三分支策略
  if n < 6 {
    let shortage = 6 - n
    // 对于短密码，插入操作可以同时解决长度和类型问题
    return max(shortage, missing_types)
  } else if n <= 20 {
    let mut replacements_for_repeats = 0
    for len in repeats {
      replacements_for_repeats += len / 3
    }
    return max(replacements_for_repeats, missing_types)
  } else { // n > 20
    let excess = n - 20
    let mut steps = excess
    let mut current_excess = excess

    // 智能删除：优先使用删除操作来修复重复序列
    // `rem_X` 代表 `length % 3 == X` 的序列
    let rem_0_lens: Array[Int] = []
    let rem_1_lens: Array[Int] = []
    let rem_2_lens: Array[Int] = []

    for len in repeats {
      if len % 3 == 0 { rem_0_lens.push(len) } 
      else if len % 3 == 1 { rem_1_lens.push(len) } 
      else { rem_2_lens.push(len) }
    }

    // 贪心策略：
    // 1. 优先用 1 次删除修复 rem_0 序列 (成本1，收益1)
    for i = 0; i < rem_0_lens.length(); i = i + 1 {
      if current_excess > 0 {
        current_excess -= 1
        rem_0_lens[i] = rem_0_lens[i] - 1
      }
    }
    
    // 2. 其次用 2 次删除修复 rem_1 序列 (成本2，收益1)
    for i = 0; i < rem_1_lens.length(); i = i + 1 {
      if current_excess >= 2 {
        current_excess -= 2
        rem_1_lens[i] = rem_1_lens[i] - 2
      }
    }

    // 3. 最后用 3 次删除修复任意剩余序列
    let all_repeats: Array[Int] = []
    for len in rem_0_lens { all_repeats.push(len) }
    for len in rem_1_lens { all_repeats.push(len) }
    for len in rem_2_lens { all_repeats.push(len) }
    let mut total_replacements_needed = 0
    for len in all_repeats {
      if current_excess > 0 && len >= 3 {
        let deletions = min(current_excess, len - 2)
        current_excess -= deletions
        total_replacements_needed += (len - deletions) / 3
      } else if len >= 3 {
        total_replacements_needed += len / 3
      }
    }

    steps += max(total_replacements_needed, missing_types)
    return steps
  }
}

// =============================================================================
// 私有辅助函数
// =============================================================================
fn is_lowercase(c: Char) -> Bool { c >= 'a' && c <= 'z' }
fn is_uppercase(c: Char) -> Bool { c >= 'A' && c <= 'Z' }
fn is_digit(c: Char) -> Bool { c >= '0' && c <= '9' }
fn max(a: Int, b: Int) -> Int { if a > b { a } else { b } }
fn min(a: Int, b: Int) -> Int { if a < b { a } else { b } }