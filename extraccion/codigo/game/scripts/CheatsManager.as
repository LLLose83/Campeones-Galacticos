package
{
   import flash.utils.Dictionary;
   import txt.TextLoader;
   
   public class CheatsManager
   {
      
      private static var _categories:Array;
      
      public static const WRONG_CODE:String = "wrong_code";
      
      public static const REPEATED_CODE:String = "repeated_code";
      
      public function CheatsManager()
      {
         super();
      }
      
      public static function LoadCodesCategories() : void
      {
         var _loc1_:Dictionary = null;
         var _loc2_:String = null;
         _categories = new Array();
         _loc1_ = TextLoader.Instance.Texts;
         for(_loc2_ in _loc1_)
         {
            if(_loc2_.indexOf("codes-") == 0)
            {
               _categories.push(_loc2_);
            }
         }
      }
      
      public static function AddCode(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         if(param1 == "")
         {
            return WRONG_CODE;
         }
         param1 = param1.toLowerCase();
         _loc3_ = true;
         _loc4_ = 0;
         while(_loc3_ && _loc4_ < _categories.length)
         {
            _loc2_ = String(_categories[_loc4_]);
            if(CodeExists(param1,TextLoader.Instance.Texts[_loc2_]))
            {
               _loc3_ = false;
            }
            else
            {
               _loc4_++;
            }
         }
         if(!_loc3_)
         {
            if(IsCodeAvailable(param1))
            {
               _loc5_ = _loc2_.substr(6);
               PersistPendingCodeAndReward(param1,_loc5_);
               return _loc5_;
            }
            return REPEATED_CODE;
         }
         return WRONG_CODE;
      }
      
      private static function IsCodeAvailable(param1:String) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         _loc4_ = true;
         _loc2_ = Persistence.getValue("usedcodes") as Array;
         if(_loc2_ != null)
         {
            _loc5_ = 0;
            while(_loc4_ && _loc5_ < _loc2_.length)
            {
               if(String(_loc2_[_loc5_]) == param1)
               {
                  _loc4_ = false;
               }
               else
               {
                  _loc5_++;
               }
            }
         }
         _loc3_ = Persistence.getValue("pendingcodes") as Array;
         if(_loc3_ != null)
         {
            _loc5_ = 0;
            while(_loc4_ && _loc5_ < _loc3_.length)
            {
               if(String(_loc3_[_loc5_]) == param1)
               {
                  _loc4_ = false;
               }
               else
               {
                  _loc5_++;
               }
            }
         }
         return _loc4_;
      }
      
      private static function CodeExists(param1:String, param2:String) : Boolean
      {
         var _loc4_:* = undefined;
         var _loc3_:Array = param2.toLowerCase().split(",");
         for each(_loc4_ in _loc3_)
         {
            if(param1 == _loc4_)
            {
               return true;
            }
         }
         return false;
      }
      
      private static function PersistPendingCodeAndReward(param1:String, param2:String) : void
      {
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         _loc3_ = Persistence.getValue("pendingcodes") as Array;
         _loc4_ = Persistence.getValue("pendingrewards") as Array;
         if(_loc3_ != null)
         {
            _loc3_.push(param1);
         }
         else
         {
            _loc3_ = new Array();
            _loc3_.push(param1);
         }
         if(_loc4_ != null)
         {
            _loc4_.push(param2);
         }
         else
         {
            _loc4_ = new Array();
            _loc4_.push(param2);
         }
         Persistence.setValues([["pendingcodes",_loc3_],["pendingrewards",_loc4_]]);
      }
   }
}

