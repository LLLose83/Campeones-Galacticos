package
{
   import com.adobe.serialization.json.JSON;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   
   public class JasonConfigLoader extends EventDispatcher
   {
      
      public static const LOAD_COMPLETE:String = "LoadComplete";
      
      private static var _instance:JasonConfigLoader = null;
      
      private var _loader:URLLoader;
      
      private var _config:Object = null;
      
      public function JasonConfigLoader(param1:SingletonBlocker)
      {
         super();
         if(param1 == null)
         {
            return;
         }
      }
      
      public static function get Instance() : JasonConfigLoader
      {
         if(!(JasonConfigLoader._instance is JasonConfigLoader))
         {
            JasonConfigLoader._instance = new JasonConfigLoader(new SingletonBlocker());
         }
         return _instance;
      }
      
      public function get data() : Object
      {
         return this._config;
      }
      
      public function LoadConfig(param1:String) : void
      {
         this._loader = new URLLoader();
         this._loader.addEventListener(Event.COMPLETE,this.onLoadComplete,false,0,true);
         this._loader.load(new URLRequest(param1));
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         var _loc2_:Function = null;
         this._loader.removeEventListener(Event.COMPLETE,this.onLoadComplete);
         _loc2_ = com.adobe.serialization.json.JSON["decode"];
         if(com.adobe.serialization.json.JSON["decode"])
         {
            _loc2_ = com.adobe.serialization.json.JSON["decode"];
         }
         else
         {
            _loc2_ = com.adobe.serialization.json.JSON["parse"];
         }
         this._config = _loc2_(this._loader.data);
         dispatchEvent(new Event(LOAD_COMPLETE));
      }
   }
}

class SingletonBlocker
{
   
   public function SingletonBlocker()
   {
      super();
   }
}
