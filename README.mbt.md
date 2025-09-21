# ZijianFeng33/strongPasswordChecker
MoonBit 强密码检验器 (strong_password)
这是一个使用 MoonBit 编写的、用于检验密码强度并计算使其变为“强密码”所需最少修改步数的库。它实现了高效的算法，能够处理长度、字符类型和重复序列等多种密码规则。

功能特性
精确计算：准确计算将任意密码修改为强密码所需的最少步数。

详细分析：提供 analyze_password 函数，不仅返回所需步数，还能列出密码存在的所有具体问题（如过短、缺少大写字母等）。

性能高效：算法具有线性时间复杂度 O(N)，能够快速处理各种长度的密码。

Unicode 安全：内部实现使用 to_array_char()，确保能正确处理包含多字节字符（如表情符号）的密码。

API 简洁：提供简单直观的函数，易于集成和使用。

什么是强密码？
一个强密码必须 同时 满足以下三个条件：

长度在 6 到 20 个字符之间（含边界）。

至少包含一个小写字母、一个大写字母和一个数字。

不包含三个或以上连续的重复字符 (例如 "aaa")。

安装
要将此库添加到您的项目中，请在您的 moon.mod.json 文件中添加以下依赖项：

JSON

{
  "deps": {
    "ZijianFeng33/strongPasswordChecker": "0.1.0" 
  }
}
请将 your_username/strong_password 替换为该库的实际发布路径。

如何使用
您可以通过导入本库来使用 strong_password_steps 和 analyze_password 两个核心函数。

1. 快速计算所需步数
如果您只需要知道将密码变强所需的最少步数，可以直接调用 strong_password_steps 函数。

代码段

// 导入库
use your_username/strong_password

fn main {
  // 示例 1: 一个过短的密码
  let password_1 = "aA1"
  let steps_1 = strong_password_steps(password_1)
  println("密码 '\{password_1}' 需要 \{steps_1} 步修改。") 
  // 输出: 密码 'aA1' 需要 3 步修改。

  // 示例 2: 一个包含重复序列的密码
  let password_2 = "aaaaaa"
  let steps_2 = strong_password_steps(password_2)
  println("密码 '\{password_2}' 需要 \{steps_2} 步修改。")
  // 输出: 密码 'aaaaaa' 需要 2 步修改。

  // 示例 3: 一个已经是强密码的例子
  let password_3 = "1337C0d3"
  let steps_3 = strong_password_steps(password_3)
  println("密码 '\{password_3}' 需要 \{steps_3} 步修改。")
  // 输出: 密码 '1337C0d3' 需要 0 步修改。
}
2. 获取详细的密码分析报告
如果您需要向用户展示密码具体不符合哪些规则，可以使用 analyze_password 函数。它会返回一个 PasswordAnalysis 结构体，其中包含了详细的问题列表。

代码段

// 导入库
use your_username/strong_password

fn main {
  let password_to_analyze = "aaaaabbbbb"
  let analysis_result = analyze_password(password_to_analyze)

  println("对密码 '\{password_to_analyze}' 的分析结果：")
  println("是否为强密码: \{analysis_result.is_strong}")
  println("所需修改步数: \{analysis_result.steps_needed}")
  
  if!analysis_result.is_strong {
    println("具体问题如下:")
    // 遍历并打印所有问题
    for issue in analysis_result.issues {
      match issue {
        PasswordIssue::MissingUppercase => println("- 缺少大写字母")
        PasswordIssue::MissingDigit => println("- 缺少数字")
        PasswordIssue::RepeatingSequence => println("- 包含连续重复的字符")
        PasswordIssue::TooShort(diff) => println("- 密码太短，还差 \{diff} 个字符")
        PasswordIssue::TooLong(diff) => println("- 密码太长，需要删除 \{diff} 个字符")
        // 可以根据需要处理其他问题类型
        _ => {}
      }
    }
  }
}
上述代码的预期输出：

对密码 'aaaaabbbbb' 的分析结果：
是否为强密码: false
所需修改步数: 2
具体问题如下:
- 缺少大写字母
- 缺少数字
- 包含连续重复的字符