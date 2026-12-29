package
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import txt.TextLoader;
   import utils.TextFieldUtils;
   
   public class ContenedorTextosDinamicos extends MovieClip
   {
      
      public var participate:TextField;
      
      public var strength:TextField;
      
      public var gameWonTitle:TextField;
      
      public var agility:TextField;
      
      public var levelNumber:TextField;
      
      public var gameWonLevelUp:TextField;
      
      public var levelLabel:TextField;
      
      public var gameWonDescription:TextField;
      
      public var defense:TextField;
      
      public function ContenedorTextosDinamicos()
      {
         var _loc2_:TextField = null;
         var _loc3_:* = undefined;
         var _loc4_:String = null;
         super();
         var _loc1_:int = this.numChildren;
         while(--_loc1_ >= 0)
         {
            _loc2_ = this.getChildAt(_loc1_) as TextField;
            if(_loc2_ is TextField && _loc2_.name != "")
            {
               _loc3_ = TextLoader.Instance.Texts[_loc2_.name];
               if(_loc3_ != undefined)
               {
                  _loc4_ = _loc3_;
                  if(_loc4_.charAt(0) == "<")
                  {
                     _loc2_.htmlText = _loc3_;
                  }
                  else
                  {
                     TextFieldUtils.SetHtmlTextPreservingFormat(_loc2_,_loc3_);
                  }
                  _loc2_.selectable = false;
               }
               else
               {
                  Debugger.Log("WARNING! - No hay texto dinamico para TextField [" + this.name + "." + _loc2_.name + "]");
               }
               _loc2_.selectable = false;
            }
         }
      }
   }
}

