package
{
   import flash.net.SharedObject;
   
   public class Persistence
   {
      
      public function Persistence()
      {
         super();
      }
      
      public static function getValue(param1:String) : Object
      {
         var _loc2_:SharedObject = SharedObject.getLocal(Config.shared_object_name);
         if(_loc2_ != null && _loc2_.data != null && _loc2_.data.hasOwnProperty(param1))
         {
            Debugger.Log("PERSISTENCE - Getting value (" + param1 + "): " + _loc2_.data[param1]);
            return _loc2_.data[param1];
         }
         Debugger.Log("PERSISTENCE - Getting value (" + param1 + "): null");
         return null;
      }
      
      public static function setValue(param1:String, param2:Object) : void
      {
         var so:SharedObject;
         var key:String = param1;
         var value:Object = param2;
         trace("PERSISTENCE - Setting value (" + key + "): " + value);
         so = SharedObject.getLocal(Config.shared_object_name);
         if(so != null && so.data != null)
         {
            so.data[key] = value;
            try
            {
               so.flush();
            }
            catch(e:Error)
            {
               trace("ERROR - Couldn\'t write SharedObject " + key);
            }
            so.close();
         }
      }
      
      public static function setValues(param1:Array) : void
      {
         var o:Array = null;
         var keysAndValues:Array = param1;
         var so:SharedObject = SharedObject.getLocal(Config.shared_object_name);
         if(so != null && so.data != null)
         {
            for each(o in keysAndValues)
            {
               trace("PERSISTENCE - Setting values (" + String(o[0]) + "): " + Object(o[1]));
               so.data[String(o[0])] = Object(o[1]);
            }
            try
            {
               so.flush();
            }
            catch(e:Error)
            {
               trace("ERROR - Couldn\'t write SharedObject " + keysAndValues);
            }
            so.close();
         }
      }
      
      public static function clearAll() : void
      {
         var so:SharedObject;
         Debugger.Log("PERSISTENCE - clearAll");
         so = SharedObject.getLocal(Config.shared_object_name);
         if(so != null)
         {
            so.clear();
            try
            {
               so.flush();
            }
            catch(e:Object)
            {
               trace("ERROR - Couldn\'t clear SharedObject");
            }
            so.close();
         }
      }
   }
}

