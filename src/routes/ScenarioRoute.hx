package routes;
import model.Obsid;
import cross.ObsidTools.*;
import views.Layout;
using poscope.wire.Actor;
import tink.template.Html;
class ScenarioRoute {
    var canvas: ObsidianCanvas;

    public function new() {
        // Charger le fichier une seule fois au démarrage
        try {
            var content = sys.io.File.getContent("./www/statics/obsid.canvas");
            this.canvas = tink.Json.parse(content);
        }
        catch (e) {
            // Fichier introuvable
            trace( "Impossible de charger le fichier obsid.canvas" + e.message);
        }
        
    }


@:get("/")
public function index(){
    var roots = getRootNodes();
    
    // Si tu n'as qu'un seul parent, tu peux rediriger direct :
    // if (roots.length == 1) {
    //     return ('/step/${roots[0].id}':tink.Url);
    // }

    // Sinon, tu affiches une liste de choix (Lancer Scénario A, B, etc.)
    return IndexView.render(roots).withLayout().render() ;
}


@:get("/step/$id")
public function showStep(id:String):Html{
   var node = canvas.nodes.filter(n -> n.id == id)[0];
    var transitions = canvas.edges.filter(e -> e.fromNode == id);
    var meta = parseNodeText(node.text);

    // On calcule si c'est une feuille morte (nœud terminal)
    var isFinal = (transitions.length == 0);

    return StepView.render(node, meta, transitions, isFinal).withLayout().render();
}

    @:post("/transition")
    public function handleAction(body:{ currentId:String, action:String }):tink.Url {
        // Trouver la destination basée sur le label de la flèche
        for (edge in canvas.edges) {
            if (edge.fromNode == body.currentId && edge.label == body.action) {
                return '/step/${edge.toNode}';
            }
        }
        return '/step/${body.currentId}'; // Erreur ou boucle
    }




    public function getRootNodes():Array<CanvasNode> {
    // 1. Récupérer tous les IDs qui sont des destinations (toNode)
    var destinationIds = canvas.edges.map(e -> e.toNode);

    // 2. Filtrer les nœuds qui ne sont JAMAIS une destination
    return canvas.nodes.filter(node -> {
        return !destinationIds.contains(node.id);
    });
}
}