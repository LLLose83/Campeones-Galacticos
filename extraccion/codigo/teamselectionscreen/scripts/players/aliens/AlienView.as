package players.aliens
{
   import flash.display.MovieClip;
   
   public class AlienView extends MovieClip
   {
      
      public var omnitrixIndex:String;
      
      public function AlienView(param1:String = "Watch2")
      {
         this.omnitrixIndex = param1;
         super();
      }
      
      public function setOmnitrixIndex(param1:String) : void
      {
         this.omnitrixIndex = param1;
      }
   }
}

