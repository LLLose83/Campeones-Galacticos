package tutorial
{
   import flash.display.MovieClip;
   import ui.UIFactory;
   import view.LayerFactory;
   
   public class TutorialManager
   {
      
      private static var _instance:TutorialManager = new TutorialManager();
      
      public static const STEP_INTRODUCTION:int = 0;
      
      public static const STEP_WATCH_SELECTION_INTRO:int = 1;
      
      public static const STEP_WATCH_SELECTION:int = 2;
      
      public static const STEP_ALIEN_SELECTION_INTRO:int = 3;
      
      public static const STEP_ALIEN_SELECTION:int = 4;
      
      public static const STEP_FIGHT_INTRO:int = 5;
      
      public static const STEP_FIGHT:int = 6;
      
      public static const STEP_TRAINING_INTRO:int = 7;
      
      public static const STEP_TRAINING:int = 8;
      
      public static const STEP_TRAINING_EMPTY:int = 9;
      
      public static const STEP_TOURNAMENT_INTRO:int = 10;
      
      public static const STEP_TOURNAMENT:int = 11;
      
      public static const STEP_CONGRATULATIONS:int = 12;
      
      public static const STEP_CONGRATULATIONS2:int = 13;
      
      private var _active:Boolean;
      
      private var _stepNumber:int;
      
      private var _sectionIndex:int;
      
      private var _tutorialStep:TutorialStep;
      
      private var _sections:Array;
      
      private var _view:MovieClip;
      
      public function TutorialManager()
      {
         super();
      }
      
      public static function get Instance() : TutorialManager
      {
         return _instance;
      }
      
      public function Initialize() : void
      {
         if(ConfigLoader.Instance.Config["tutorial_active"] == "true")
         {
            this._active = !Boolean(Persistence.getValue("tutorialFinished"));
            if(this._active)
            {
               this._view = MovieClip(ExternalLoader.Instance.GetNewInstance("TutorialAsset","tutorial.swf"));
               this._tutorialStep = new TutorialStep();
               this.CreateSections();
               this._sectionIndex = int(Persistence.getValue("tutorialSection"));
               this._stepNumber = this._sections[this._sectionIndex][0];
            }
         }
         else
         {
            this._active = false;
            this._stepNumber = 999999999992;
         }
      }
      
      private function CreateSections() : void
      {
         this._sections = new Array();
         this._sections.push([STEP_INTRODUCTION,STEP_WATCH_SELECTION_INTRO,STEP_WATCH_SELECTION]);
         this._sections.push([STEP_ALIEN_SELECTION_INTRO,STEP_ALIEN_SELECTION]);
         this._sections.push([STEP_FIGHT_INTRO,STEP_FIGHT]);
         this._sections.push([STEP_TRAINING_INTRO,STEP_TRAINING,STEP_TRAINING_EMPTY]);
         this._sections.push([STEP_TOURNAMENT_INTRO,STEP_TOURNAMENT]);
         this._sections.push([STEP_CONGRATULATIONS,STEP_CONGRATULATIONS2]);
      }
      
      public function IsActive() : Boolean
      {
         return this._active;
      }
      
      public function GetStep() : int
      {
         return this._stepNumber;
      }
      
      public function GetSection() : int
      {
         return this._sectionIndex;
      }
      
      public function MustShow(param1:int) : Boolean
      {
         return this._active && this._stepNumber == param1;
      }
      
      public function ShowCurrentStep() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         if(this._active)
         {
            _loc2_ = 0;
            while(_loc2_ < this._view.numChildren)
            {
               this._view.getChildAt(_loc2_).visible = false;
               _loc2_++;
            }
            _loc1_ = MovieClip(this._view.getChildAt(this._stepNumber));
            if(_loc1_ != null)
            {
               LayerFactory.Instance.GetLayer(LayerFactory.TUTORIAL).addChild(this._view);
               this._tutorialStep.Show(_loc1_);
            }
            this.ShowTutorial();
         }
      }
      
      private function ShowTutorial() : void
      {
         switch(this._stepNumber)
         {
            case STEP_WATCH_SELECTION:
               UIFactory.Instance.WatchSelection.FadeIn();
               break;
            case STEP_ALIEN_SELECTION:
               UIFactory.Instance.FirstAlienSelection.FadeIn();
               break;
            case STEP_FIGHT_INTRO:
               UIFactory.Instance.Map.EnableQuickBattle();
               break;
            case STEP_TRAINING_INTRO:
               UIFactory.Instance.Map.EnableTraining();
               break;
            case STEP_TOURNAMENT_INTRO:
               UIFactory.Instance.Map.EnableTournament();
         }
      }
      
      public function StepComplete(param1:int) : void
      {
         var _loc2_:Array = null;
         if(this._active)
         {
            if(this._stepNumber == param1)
            {
               _loc2_ = this._sections[this._sectionIndex] as Array;
               ++this._stepNumber;
               if(_loc2_[_loc2_.length - 1] < this._stepNumber)
               {
                  ++this._sectionIndex;
                  if(this._sectionIndex == this._sections.length)
                  {
                     this._active = false;
                     Persistence.setValues([["tutorialFinished",true],["tutorialSection",this._sectionIndex]]);
                     this.Destroy();
                     UIFactory.Instance.Map.CheckNewRewards();
                  }
                  else
                  {
                     Persistence.setValue("tutorialSection",this._sectionIndex);
                  }
               }
            }
         }
      }
      
      public function HideAll() : void
      {
         var _loc1_:int = 0;
         if(this._active)
         {
            _loc1_ = 0;
            while(_loc1_ < this._view.numChildren)
            {
               this._view.getChildAt(_loc1_).visible = false;
               _loc1_++;
            }
         }
      }
      
      private function Destroy() : void
      {
         if(this._view.parent != null)
         {
            this._view.parent.removeChild(this._view);
            this._view = null;
         }
      }
   }
}

