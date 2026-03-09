package apis;

#if server
import asys.io.File;
import asys.FileSystem;
import image.Image;
#end

using Debug;
using tink.CoreApi;
using haxe.io.Path;

class ImageApi {
	#if server
	public function new() {}

	public static function getResizedImage(path:String, ?taille:Taille):Promise<Pair<String, String>> {
		if (taille == null)
			taille = Taille.Square;
		
		if (['gif', 'jpg', 'jpeg', 'png'].indexOf(path.extension().toLowerCase()) == -1){
			trace("-one"+path);
			return Promise.lift(new Pair(path, taille.toName()));
		}
		var dir = path.directory().addTrailingSlash() + "thumb";
		var thumbPath = "" + dir + "/" + taille.toName() + path.withoutDirectory();
		var relativeThumbPath = dir + "/" + taille.toName() + path.withoutDirectory();
		trace( "one");
		return FileSystem.exists(thumbPath)
			.next(exists -> return Promise.inParallel([getModTime("" + path), getModTime(thumbPath)]).next(ret -> (!exists || (ret[0] > ret[1]))))
			.next(b -> {
				trace( "two");
				if (b)
					return FileSystem.createDirectory("" + dir)
				else
					return Promise.lift(Noise);
			})
			.next(p -> 
				
				return Image.resize("" + path.Log("imageresize"), thumbPath, {
				engine: Engine.ImageMagick,

				width: taille.w,
				height: taille.h,
				crop: taille.crop.Log("crop"),
				focus: taille.focus
			})
				
			
			)

			.next(p -> new Pair(relativeThumbPath.Log("three"), taille.toName()))
			.tryRecover(err->err.Log('frr'));
	}

	static function getModTime(path:String):Promise<Float> {
		return FileSystem.stat(path).next((st) -> st.mtime.getTime()).map(function(o) {
			return switch (o) {
				case Success(s): s;
				case Failure(f): .0;
			}
		});
	}
	#end

	public static function getThumb(path:String, thumb:Taille):String {
		if (path == null)
			return "";
		var all = Taille.all();
		
		for (a in all) {
			var taille = a.toName();
			if (StringTools.contains(path, taille))
				return StringTools.replace(path, taille, thumb.toName().Log("name")).Log("4");
		}

		return path;
	}
#if server
	public static function removeFile(path:String, formats:Array<Taille>):Promise<Array<Noise>> {
		var filesToBeRemoved = [];

		var rem = function(_path) {
			filesToBeRemoved.push(FileSystem.exists(_path).next(b -> if (b) asys.FileSystem.deleteFile(_path) else Promise.NOISE));

		}
		for (taille in formats) {
			var thumb = getThumb(path, taille).addRoot();
			rem(thumb);
		}
		
		return Promise.inSequence(filesToBeRemoved);
	}
#end
}

@:publicFields
@:structInit
class Resizr {
	var n:String = "nada";
	var w:Int = 2;
	var h:Int = 3;
	var crop:Bool = false; // Defaults to true
	var focus:{x:Float, y:Float} = {x: .5, y: .5};

	public function new(n:String, w:Int, h:Int, ?crop:Bool, ?focus:{x:Float, y:Float}) {
		this.n = n;
		this.w = w;
		this.h = h;
		this.crop = crop;
		this.focus = focus;
	}
}

@:forward
abstract Taille(Resizr) from Resizr to Resizr {

	public static var MiniSquare:Taille = {
		n: "MiniSquare",
		w: 60,
		h: 60,
		crop: true
	};

	public static var Square:Taille = {
		n: "Square",
		w: 193,
		h: 193,
		crop: true
	};
	public static var Long:Taille = {
		n: "Long",
		w: 600,
		h: 300,
		crop: false
	};
	public static var Screen:Taille = {
		n: "Screen",
		w: 800,
		h: 600,
		crop: false
	};
	public static var Original:Taille = {
		n: "Original",
		w: 1000,
		h: 1000,
		crop: false,
	
	};

	public static function all():Array<Taille> {
		return [Square, Long, Screen, Original];
	}

	inline function new(i:Resizr) {
		this = i;
	}

	@:to
	public static function toStr(t:Taille):String {
		return '${t.w}*${t.h}_';
	}

	@:to
	public static function toName(t:Taille):String {
		return t.n;
	}
}
