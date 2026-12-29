package utils
{
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class TextFieldUtils
   {
      
      public function TextFieldUtils()
      {
         super();
      }
      
      public static function SetTextPreservingFormat(param1:TextField, param2:String) : void
      {
         if(param2 == null)
         {
            return;
         }
         var _loc3_:TextFormat = param1.getTextFormat();
         param1.text = param2;
         param1.setTextFormat(_loc3_);
      }
      
      public static function SetHtmlTextPreservingFormat(param1:TextField, param2:String) : void
      {
         if(param2 == null)
         {
            return;
         }
         var _loc3_:TextFormat = param1.getTextFormat();
         param1.htmlText = param2;
         param1.setTextFormat(_loc3_);
      }
   }
}

