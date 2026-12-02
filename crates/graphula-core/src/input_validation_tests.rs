use crate::{parse_batch_jsonl, parse_labeled_jsonl};

fn batch_err(jsonl: &str) -> String {
    parse_batch_jsonl(jsonl).unwrap_err().to_string()
}

fn labeled_err(jsonl: &str) -> String {
    parse_labeled_jsonl(jsonl).unwrap_err().to_string()
}

#[test]
fn non_object_params_are_rejected_with_id_and_line() {
    let src = "{\"id\":\"a\",\"params\":{\"x\":1}}\n\n{\"id\":\"b\",\"params\":[\"x\"]}";
    let e = batch_err(src);
    assert!(
        e.contains("line 3") && e.contains("id 'b'") && e.contains("'params'"),
        "{e}"
    );
    let e = labeled_err("{\"id\":\"b\",\"params\":\"x\",\"expected\":{}}");
    assert!(
        e.contains("line 1") && e.contains("id 'b'") && e.contains("'params'"),
        "{e}"
    );
}

#[test]
fn non_object_circumstances_are_rejected() {
    let e = batch_err("{\"id\":\"c\",\"circumstances\":[\"k\"]}");
    assert!(
        e.contains("line 1") && e.contains("id 'c'") && e.contains("'circumstances'"),
        "{e}"
    );
    let e = labeled_err("{\"circumstances\":null}");
    assert!(e.contains("line 1") && e.contains("'circumstances'"), "{e}");
}

#[test]
fn unknown_top_level_key_is_rejected() {
    let e = batch_err("{\"id\":\"t\",\"param\":{\"x\":\"1\"}}");
    assert!(
        e.contains("line 1") && e.contains("id 't'") && e.contains("unknown key 'param'"),
        "{e}"
    );
    let e = labeled_err("{\"id\":\"t\",\"lable\":{}}");
    assert!(e.contains("unknown key 'lable'"), "{e}");
}

#[test]
fn documented_keys_still_parse_in_both_readers() {
    let line = "{\"id\":\"ok\",\"circumstances\":{\"k\":\"v\"},\"params\":{\"x\":\"1\"},\"expected\":{\"o\":\"y\"}}";
    assert_eq!(parse_batch_jsonl(line).unwrap().len(), 1);
    assert_eq!(parse_labeled_jsonl(line).unwrap().len(), 1);
}
