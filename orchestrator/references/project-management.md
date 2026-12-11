# 项目目录与状态记录

## 根目录

默认 `%USERPROFILE%\Documents\AI工程招投标工作区`；若设置环境变量 `TENDER_WORKSPACE`，以该变量为准。一键安装脚本会自动创建该目录并按阶段建好子目录。

## 单项目目录命名

`<项目编号>_<项目简称>`，例如：

```text
02_待投标项目/A3300000090012775001001_星澜湾改造/
```

项目目录内按阶段存放：

```text
01_公告信息/ 02_招标文件/ 03_分析报告/ 04_企业资料/
05_响应矩阵/ 06_初稿/ 07_终稿/ 08_审核/ 09_递交/ 10_结果/
```

## state.jsonl 字段

```json
{
  "project_id": "...",
  "stage": "DISCOVERED",
  "input_files": [],
  "output_files": [],
  "skill": "collect-bid-notices",
  "source": "ggzy",
  "status": "success",
  "time": "2026-12-11T14:00:00+08:00",
  "error": null,
  "human_approval": null
}
```

`source` 取值 `ztb` 或 `ggzy`，标识该记录的**实际取数来源**（见 `data-sources.md`），必填、不得留空、不得按优先源回填。

## 禁止事项

- 不同项目共用人员证书、报价、业绩文件。
- 覆盖原始公告或招标文件。
- 删除历史状态记录。
