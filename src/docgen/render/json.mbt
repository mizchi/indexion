// JSON rendering for documentation.

///|
/// Render complete documentation data as JSON.
pub fn render_json(graph : @graph.CodeGraph) -> String {
  // Extract all data
  let decls = @query.extract_declarations(graph)
  let deps = @query.extract_module_deps(graph)
  let calls = @query.extract_call_graph(graph)
  let hierarchy = @query.extract_type_hierarchy(graph)
  let refs = @query.extract_references(graph)
  // Build JSON object
  let obj : Map[String, Json] = {}
  // Add modules
  let modules_arr : Array[Json] = []
  for entry in graph.get_modules() {
    let m = entry.1
    let m_obj : Map[String, Json] = {}
    m_obj.set("id", ToJson::to_json(m.id))
    match m.file {
      Some(f) => m_obj.set("file", ToJson::to_json(f))
      None => ()
    }
    modules_arr.push(Json::object(m_obj))
  }
  obj.set("modules", Json::array(modules_arr))
  // Add symbols (declarations)
  let symbols_arr : Array[Json] = []
  for decl in decls {
    let s_obj : Map[String, Json] = {}
    s_obj.set("id", ToJson::to_json(decl.id))
    s_obj.set("name", ToJson::to_json(decl.name))
    s_obj.set("kind", ToJson::to_json(decl.kind))
    s_obj.set("module", ToJson::to_json(decl.module_id))
    match decl.doc {
      Some(d) => s_obj.set("doc", ToJson::to_json(d))
      None => ()
    }
    symbols_arr.push(Json::object(s_obj))
  }
  obj.set("symbols", Json::array(symbols_arr))
  // Add dependencies
  let deps_arr : Array[Json] = []
  for dep in deps {
    let d_obj : Map[String, Json] = {}
    d_obj.set("from", ToJson::to_json(dep.from))
    d_obj.set("to", ToJson::to_json(dep.to))
    match dep.via {
      Some(v) => d_obj.set("via", ToJson::to_json(v))
      None => ()
    }
    match dep.dep_kind {
      Some(k) => d_obj.set("dep_kind", ToJson::to_json(k))
      None => ()
    }
    deps_arr.push(Json::object(d_obj))
  }
  obj.set("dependencies", Json::array(deps_arr))
  // Add calls
  let calls_arr : Array[Json] = []
  for call in calls {
    let c_obj : Map[String, Json] = {}
    c_obj.set("caller", ToJson::to_json(call.caller))
    c_obj.set("callee", ToJson::to_json(call.callee))
    c_obj.set("file", ToJson::to_json(call.file))
    calls_arr.push(Json::object(c_obj))
  }
  obj.set("calls", Json::array(calls_arr))
  // Add type hierarchy
  let hier_arr : Array[Json] = []
  for rel in hierarchy {
    let h_obj : Map[String, Json] = {}
    h_obj.set("child", ToJson::to_json(rel.child))
    h_obj.set("parent", ToJson::to_json(rel.parent))
    h_obj.set("relation", ToJson::to_json(rel.relation))
    hier_arr.push(Json::object(h_obj))
  }
  obj.set("hierarchy", Json::array(hier_arr))
  // Add references
  let refs_arr : Array[Json] = []
  for ref_ in refs {
    let r_obj : Map[String, Json] = {}
    r_obj.set("symbol", ToJson::to_json(ref_.symbol))
    r_obj.set("site", ToJson::to_json(ref_.ref_site))
    r_obj.set("kind", ToJson::to_json(ref_.ref_kind))
    refs_arr.push(Json::object(r_obj))
  }
  obj.set("references", Json::array(refs_arr))
  Json::object(obj).stringify()
}

///|
/// Render graph structure as JSON (simplified).
pub fn render_graph_json(graph : @graph.CodeGraph) -> String {
  graph.to_json_string()
}
