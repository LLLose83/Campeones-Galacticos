package ui.battle
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   import players.skills.Skill;
   
   public class SkillDisplayer
   {
      
      private var _view:MovieClip;
      
      private var _container:MovieClip;
      
      private var _onComplete:Function;
      
      public function SkillDisplayer(param1:MovieClip)
      {
         var _loc2_:int = 0;
         super();
         this._container = param1;
         this._view = ExternalLoader.Instance.GetNewInstance("SkillDisplayerAsset","battlehud.swf") as MovieClip;
         this._view.visible = false;
         this._view.x = -321.5;
         this._view.y = 243.45;
         _loc2_ = 0;
         while(_loc2_ < this._view.numChildren)
         {
            MovieClip(this._view.getChildAt(_loc2_)).stop();
            _loc2_++;
         }
      }
      
      private function onSkillFinished(param1:Event) : void
      {
         this._view.removeEventListener("skillFinished",this.onSkillFinished);
         this._view.visible = false;
         if(this._view.parent != null)
         {
            this._view.parent.removeChild(this._view);
         }
         if(this._onComplete != null)
         {
            this._onComplete();
         }
      }
      
      public function ShowSkill(param1:int, param2:int, param3:String, param4:String, param5:Function) : void
      {
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:MovieClip = null;
         this._onComplete = param5;
         if(param1 == Skill.ATTACK)
         {
            _loc6_ = "attack";
         }
         else
         {
            _loc6_ = "defense";
         }
         if(param2 == 1)
         {
            _loc6_ += "P1";
         }
         else
         {
            _loc6_ += "P2";
         }
         _loc8_ = MovieClip(this._view.getChildByName(_loc6_));
         _loc7_ = 0;
         while(_loc7_ < this._view.numChildren)
         {
            this._view.getChildAt(_loc7_).visible = this._view.getChildAt(_loc7_) == _loc8_;
            _loc7_++;
         }
         TextField(MovieClip(_loc8_.getChildByName("text")).getChildByName("text_txt")).text = param4.toUpperCase();
         MovieClip(_loc8_.getChildByName("inner_mc")).gotoAndStop(param3);
         this._view.visible = true;
         this._container.addChild(this._view);
         this._view.addEventListener("skillFinished",this.onSkillFinished);
         _loc8_.gotoAndPlay(2);
         Sfx.PlaySound("SkillAnnouncement");
      }
      
      public function get view() : MovieClip
      {
         return this._view;
      }
      
      public function Destroy() : void
      {
         this._onComplete = null;
         if(this._view.parent != null)
         {
            this._view.parent.removeChild(this._view);
         }
         this._view.removeEventListener("skillFinished",this.onSkillFinished);
         this._view = null;
      }
   }
}

