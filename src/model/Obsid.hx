package model;

typedef CanvasNode = {
    var id: String;
    var x: Float;
    var y: Float;
    var width: Int;
    var height: Int;
    var type: String;
    var text: String; // C'est ici que tu stockes ta config (ex: "view: card_A")
}

typedef CanvasEdge = {
    var id: String;
    var fromNode: String;
    var toNode: String;
    @:optional var label: String; // Ton ID de transition (ex: "next")
}

typedef ObsidianCanvas = {
    var nodes: Array<CanvasNode>;
    var edges: Array<CanvasEdge>;
}