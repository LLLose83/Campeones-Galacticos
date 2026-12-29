package txt
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.utils.Dictionary;
   
   public class TextLoader extends EventDispatcher
   {
      
      public static const LOAD_COMPLETE:String = "LoadComplete";
      
      private static var _instance:TextLoader = null;
      
      private var _loader:URLLoader = null;
      
      private var _texts:Dictionary = null;
      
      public function TextLoader(param1:SingletonBlocker)
      {
         super();
         if(param1 == null)
         {
            return;
         }
         this._texts = new Dictionary();
      }
      
      public static function get Instance() : TextLoader
      {
         if(!(TextLoader._instance is TextLoader))
         {
            TextLoader._instance = new TextLoader(new SingletonBlocker());
         }
         return _instance;
      }
      
      public function get Texts() : Dictionary
      {
         return this._texts;
      }
      
      public function LoadTexts(param1:String) : void
      {
         this._loader = new URLLoader();
         this._loader.addEventListener(Event.COMPLETE,this.OnXmlLoaded,false,0,true);
         this._loader.load(new URLRequest(param1));
      }
      
      private function OnXmlLoaded(param1:Event) : void
      {
         this._loader.removeEventListener(Event.COMPLETE,this.OnXmlLoaded);
         this.ParseTexts(this._texts,new XML(param1.target.data));
         dispatchEvent(new Event(LOAD_COMPLETE));
      }
      
      private function ParseTexts(param1:Dictionary, param2:XML) : void
      {
         var _loc3_:XML = null;
         for each(_loc3_ in param2.term)
         {
            param1[_loc3_.@key.toString()] = _loc3_.toString();
         }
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
