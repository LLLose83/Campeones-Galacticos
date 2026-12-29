package
{
   import flash.utils.getTimer;
   
   public class Debugger
   {
      
      private static var _debugging:Boolean = true;
      
      private static var _logCount:int = 1;
      
      public function Debugger()
      {
         super();
      }
      
      public static function Initialize(param1:Boolean) : void
      {
         _debugging = param1;
         _logCount = 0;
      }
      
      public static function Log(param1:Object, param2:Boolean = false) : *
      {
         if(!_debugging)
         {
            return;
         }
         var _loc3_:String = param1.toString();
         if(param2)
         {
            _loc3_ = String("@ " + getTimer() + " ms  -->  ").concat(_loc3_);
         }
         _loc3_ = String(++_logCount).concat(") ").concat(_loc3_);
         trace(_loc3_);
      }
      
      public static function LogStack(param1:Boolean = false) : void
      {
         if(!_debugging)
         {
            return;
         }
         var _loc2_:Error = new Error();
         var _loc3_:String = String("============ STACK ============\n").concat(_loc2_.getStackTrace());
         if(param1)
         {
            _loc3_ = String("@ " + getTimer() + " ms  -->  ").concat(_loc3_);
         }
         _loc3_ = _loc3_.concat("\n===============================");
         _loc3_ = String(++_logCount).concat(") ").concat(_loc3_);
         trace(_loc3_);
      }
      
      public static function ResetCounter() : void
      {
         _logCount = 0;
      }
      
      public static function set debugging(param1:Boolean) : void
      {
         _debugging = param1;
      }
      
      public static function get debugging() : Boolean
      {
         return _debugging;
      }
   }
}

