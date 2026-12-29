package
{
   import flash.display.MovieClip;
   import txt.TextLoader;
   
   public class MovieClipConFramePorIdioma extends MovieClip
   {
      
      public function MovieClipConFramePorIdioma()
      {
         super();
         var _loc1_:String = TextLoader.Instance.Texts["frame_label_for_" + this.name];
         if(_loc1_ == null)
         {
            _loc1_ = TextLoader.Instance.Texts["frame_label_default"];
         }
         if(_loc1_ != null)
         {
            this.gotoAndStop(_loc1_);
         }
      }
   }
}

