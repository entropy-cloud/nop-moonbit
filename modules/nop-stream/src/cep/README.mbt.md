# src/cep — CEP 模式代数 + NFA 匹配语义

上游 nop-stream-cep pattern/ 14 类 + nfa/ 20 类（纯算法子集）@5b0e96ca；
CepOperator/PatternStream/model _gen/运行时装配=宿主。

- 模式代数：Quantifier（组合子 typed fail 矩阵）+ Times 校验 + Pattern
  构造器链（begin/next/followedBy(Any)/notNext/notFollowedBy/where/or/
  optional/oneOrMore/times/greedy/consecutive/combinations/within）+
  GroupPattern + WithinType；Cond[T] 单 enum 覆盖 9 条件类（INV-C1/C2）。
- NFA：DeweyNumber（兼容/递增/加阶/解析/溢出，INV-C3）+ SharedBuffer 纯内存
  投影（put/lock/release 引用计数/extractPatterns DFS）+ `nfa_process`
  单事件步（决策图 TAKE/IGNORE/PROCEED + 版本预算 + start 重注入 +
  Stop 丢路，INV-C4）+ compile_nfa 链编译（NOT proceed→Stop 形状）+
  AfterMatchSkipStrategy 族 prune（INV-C5）。
- 降级：times 计数状态机=声明面；advanceTime/超时/待定态=宿主。
