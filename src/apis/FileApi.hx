package apis;
import asys.FileSystem;
import mime.Mime;
import mimo.Group;
using tink.CoreApi;
import apis.ImageApi;

#if server
import tink.web.forms.FormFile;
using tink.io.Source;
using Mots;
using haxe.io.Path;
#end
import tink.http.StructuredBody.UploadedFile;

using Debug;

//typedef MiniMaxImage={name:String,thumb:String};
class FileApi{
#if server
	
		//max file size by default =10MB
		//return a map like ["screen"=>"./uploads/thumb/kldlskd_Screen.jp",
		//				"square"=>"./uploads/thumb/kldlskd_Screen.jp"] etc..
    public static function saveImg(img:Null<FormFile>,thepath:String,?accept:Group,?maxSize:Int=10000000):Promise<Map<String,String>> {
		//var thepath=thepath.Log().normalize().addTrailingSlash().directory().Log("normalize"); //to be sure 
		//var thepath=thepath.Log().normalize().addTrailingSlash().directory().Log("normalize"); //to be sure 
		// if( thepath.substr(0,2)=="./")
		// 	thepath= "./"+_thepath;
		trace( "thepath="+thepath);
		var map:Map<String,String>=[];
		
		if (img != null){
			var cleanName = Mots.uuid() + "_" + img.fileName.cleanFile();
			if(!checkMime(img.mimeType,accept)) return Promise.lift(new Error("format not acceptid:"+Mime.extension(img.mimeType) + "paf"));
			if(!checkSize(img.size,maxSize)) return Promise.lift(new Error(img.size +" is too big"));
		return img.saveTo('${thepath.Log()}/$cleanName')
			.next(noise->{
				var originalthumbPromise=ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.Original);
				var screenthumbPromise=ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.Screen);
				var squareThumbPromise=ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.Square);
				var minisquareThumbPromise=ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.MiniSquare);
				//var squareThumbPromise=ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.Square);
				Promise.inSequence([originalthumbPromise,screenthumbPromise,squareThumbPromise,minisquareThumbPromise]);
				
				///originalthumbPromise;
			})
			.mapError(err->err.Log('maperr'))
			//.next(paths-> {name:paths[0].Log("screen"),thumb:paths[1].Log('thumb')}) //Screen&thumb
			.next(paths->{
				
				//var ereg= new EReg('([^/]*)(_)',"g") ; //match word between / and _
				for( path in paths){
					trace( "pathhh"+path);
					//var thumbName=Mots.betweenDiffChars(path,"/","_").toLowerCase();
					map.set(path.b,path.a);
				}
				return map.Log('pathpmap');
				})
				.next( map->
					FileSystem.deleteFile('${thepath.Log()}/$cleanName')
					.next(n->map)
					
				)
			//.next(noise->ImageApi.getResizedImage('${thepath}/${cleanName}',Taille.Screen))
			//.next(path->ImageApi.getResizedImage('${thepath}/${cleanName}'))
			//.next(path->{name:'${thepath}/${cleanName}',thumb:path});
			.mapError(err->err.Log());
		}else{
			//return Promise.lift(null);
			return Promise.lift(map);
		}
	}


	public static function saveFile(img:Null<FormFile>,thepath:String):Promise<Noise> {
		thepath=thepath.normalize().addTrailingSlash().directory(); //to be sure 
		if (img != null){
			var cleanName = img.fileName.cleanFile();
		return 	img.saveTo('${thepath}/$cleanName');
		
		}else{
			return Promise.lift({name: null});
		}
	}

	//todo check Mime 
	public static function saveSound(sound:Null<FormFile>,thepath:String):Promise<{name:String, length:Int}> {
		thepath=thepath.normalize().addTrailingSlash().directory(); //to be sure 
		if (sound != null)
			return sound.read().all().next(function(chunk) {
				var cleanSoundName = sound.fileName.cleanFile();
				sys.io.File.saveBytes('${thepath}/$cleanSoundName', chunk.toBytes());
				return {name: cleanSoundName, length: chunk.length};
			});
		else
			return Promise.lift({name: null, length: null});
	}
#end
	public static function checkSize(size:Int,max:Int):Bool{
		//trace('size=$size');
		if( size < max) return true;
		return false;
	}
	public static function checkMime(_mime:String,?accept:Group):Bool{
		if (accept==null) accept=IMGS;
		var ext:mimo.Group.ExtGroup=Mime.extension(_mime);
		trace( ext);
		if((ext:ExtGroup).toGroup() == accept)
		return true;
		return false;
	}





}