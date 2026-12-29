package
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import txt.TextLoader;
   import utils.TextFieldUtils;
   
   public class ContenedorTextosDinamicos extends MovieClip
   {
      
      public var TutorialStepCongratulationsText:TextField;
      
      public var TutorialStepIntroText:TextField;
      
      public var TutorialStepFightText:TextField;
      
      public var TutorialStepAlienText:TextField;
      
      public var TutorialStepTournamentText:TextField;
      
      public var TutorialStepWatchText:TextField;
      
      public var TutorialStepCongratulations2Text:TextField;
      
      public var TutorialStepTrainingText:TextField;
      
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

