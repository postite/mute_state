package cross;
using StringTools;
class ObsidTools {
    

public static function parseNodeText(text:String):Map<String, String> {
    var lines = text.split("\n");
    var map = new Map<String, String>();
    for (line in lines) {
        if (line.indexOf(":") != -1) {
            var parts = line.split(":");
            map.set(parts[0].trim(), parts[1].trim());
        }
    }
    return map;
}

}